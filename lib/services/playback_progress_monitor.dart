import 'dart:async';
import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_player/entities/sessions/content_to_play.dart';
import 'package:flutter_player/entities/sessions/items_to_play.dart';
import 'package:flutter_player/playback_engines/playback_engine.dart';
import 'package:flutter_player/playback_engines/playback_types.dart';
import 'package:flutter_player/services/playback_session_queue.dart';

/// Playback Progress Monitor
///
/// Watches the playback engine's events and keeps the [PlaybackSessionQueue]
/// informed: it moves on when a file finishes or fails to load, reports
/// listening time, and notices when the content playing within a file
/// changes.
///
/// Translated from player-services `playback-progress-monitor.ts`. The
/// abstract `rtNotify` hook notifyChange callback.
class PlaybackProgressMonitor {
  PlaybackProgressMonitor(this.playerEngine, this.sessionQueue, this.notifyChange) {
    _subscriptions
      ..add(playerEngine.playbackStatusStream.listen(_playbackStatusUpdated))
      ..add(playerEngine.playbackErrorStream.listen(_playbackErrorEncountered))
      ..add(playerEngine.playbackProgressStream.listen((progress) {
        _playbackProgressUpdated(progress);
        _checkIfContentChanged(progress);
      }));
  }

  final PlaybackEngineBase playerEngine;
  final PlaybackSessionQueue sessionQueue;
  final void Function(PlaybackNotification) notifyChange;

  final _subscriptions = <StreamSubscription<Object?>>[];

  /// Consecutive load errors after which the monitor stops skipping ahead.
  static const _maxLoadErrors = 10;
  var _loadErrorCount = 0;
  var _firstPlayStarted = false;

  // Listening time tracking. Listening time is reported after 1 second, then
  // after 9 more, then 20 more, then every 90.
  static const _ltReportIntervals = [
    Duration(seconds: 1),
    Duration(seconds: 9),
    Duration(seconds: 20),
    Duration(seconds: 90),
  ];

  /// A position change this big or bigger is a seek, not listening.
  static const _ltMaxChange = Duration(milliseconds: 800);
  var _ltReportsSent = 0;
  var _ltLastPosition = Duration.zero;
  var _ltSinceLastReport = Duration.zero;

  // Current content
  var _currentMediaPosition = Duration.zero;
  var _currentMediaDuration = Duration.zero;
  ContentToPlay? _currentContentPlaying;
  PlayerItemToPlay? _currentItemPlaying;

  Duration get currentMediaPosition => _currentMediaPosition;
  Duration get currentMediaDuration => _currentMediaDuration;
  ContentToPlay? get currentContentPlaying => _currentContentPlaying;

  /// The scheduling item (show or segment) playing.
  PlayerItemToPlay? get currentItemPlaying => _currentItemPlaying;

  /// Stops listening to the player engine.
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
  }

  void _playbackStatusUpdated(PlaybackStatusEvent playbackStatus) {
    final source = playbackStatus.source;
    final mediaToPlay = source is MediaToPlay ? source : null;
    switch (playbackStatus.eventId) {
      case PlaybackStatusType.started:
        if (!_firstPlayStarted) {
          _firstPlayStarted = true;
          _notify(PlaybackNotificationType.firstAudioStarted,
              message: 'Content started playing.');
        }
        sessionQueue.handlePlaybackStarted();

      case PlaybackStatusType.finished:
        _updateListeningTime();
        final contentPlayed = _currentContentPlaying;
        contentPlayed?.finishedAt ??= DateTime.now();
        // Cleared so the next file's first content isn't reported as a
        // change from this one.
        _currentContentPlaying = null;
        sessionQueue.handleContentChanged(null, contentPlayed, mediaToPlay);

        if (mediaToPlay != null && mediaToPlay.lastItem) {
          sessionQueue.outOfContent(GotoNextSource.mixPlayedOut);
        } else {
          sessionQueue.gotoNextMediaToPlay(GotoNextSource.contentLoaded);
        }

      case PlaybackStatusType.fileLoaded:
        // A file loaded, so the load errors are over.
        _loadErrorCount = 0;
        _ltReportsSent = 0;
        _ltSinceLastReport = Duration.zero;
        _ltLastPosition = Duration.zero;
        final schedulingItem = mediaToPlay?.schedulingItem;
        if (schedulingItem != null &&
            schedulingItem.uid != _currentItemPlaying?.uid) {
          _currentItemPlaying = schedulingItem;
          _notify(PlaybackNotificationType.schedulingItemChanged,
              message: 'New Scheduling Item: ${schedulingItem.uid}');
        }

      default:
        break;
    }
  }

  void _playbackProgressUpdated(PlaybackProgressEvent pbProgress) {
    _currentMediaPosition = pbProgress.position;
    _currentMediaDuration = pbProgress.duration;

    // Count small steps forward as listening; bigger jumps are seeks.
    final change = pbProgress.position - _ltLastPosition;
    if (change > Duration.zero && change < _ltMaxChange) {
      _ltSinceLastReport += change;
    }
    _ltLastPosition = pbProgress.position;

    final interval =
        _ltReportIntervals[min(_ltReportsSent, _ltReportIntervals.length - 1)];
    if (_ltSinceLastReport > interval) {
      _ltReportsSent++;
      _updateListeningTime();
    }
  }

  /// Checks if the content playing within the current media item has
  /// changed. Called on every progress event.
  void _checkIfContentChanged(PlaybackProgressEvent pbProgress) {
    final mediaToPlay = pbProgress.source;
    if (mediaToPlay is! MediaToPlay) {
      return;
    }
    final seconds =
        pbProgress.position.inMicroseconds / Duration.microsecondsPerSecond;
    final newContent = mediaToPlay.getContentPlayingAt(seconds);
    final current = _currentContentPlaying;

    if (newContent != null) {
      if (current == null) {
        // First content started
        newContent.startedAt = DateTime.now();
        _currentContentPlaying = newContent;
        sessionQueue.handleContentChanged(newContent, null, mediaToPlay);
      } else if (newContent.uid != current.uid) {
        // Content changed
        final now = DateTime.now();
        current.finishedAt = now;
        newContent.startedAt = now;
        _currentContentPlaying = newContent;
        sessionQueue.handleContentChanged(newContent, current, mediaToPlay);
      }
    } else if (current != null) {
      // Content finished
      debugPrint('${current.uid} finished playing.');
      current.finishedAt = DateTime.now();
      _currentContentPlaying = null;
      sessionQueue.handleContentChanged(null, current, mediaToPlay);
    }
  }

  void _playbackErrorEncountered(PlaybackErrorEvent error) {
    debugPrint('Playback error: ${error.errorType.name} - ${error.message}');
    switch (error.errorType) {
      case PlaybackErrorType.load:
        _loadErrorCount++;
        if (_loadErrorCount < _maxLoadErrors) {
          debugPrint('Load error, skipping: $_loadErrorCount');
          sessionQueue.gotoNextMediaToPlay(GotoNextSource.contentLoaded,
              startPlaying: true);
        } else {
          _notify(PlaybackNotificationType.loadError,
              message: 'Unable to find tracks to play.');
        }

      case PlaybackErrorType.playback:
        _notify(PlaybackNotificationType.playbackError,
            message: 'Your device stopped playback from starting, please press the play button to start playback.');

      default:
        _notify(PlaybackNotificationType.info,
            message: 'There was an error encountered.');
    }
  }

  /// Reports the whole seconds listened since the last report. The fraction
  /// left over is kept for the next report.
  void _updateListeningTime() {
    final seconds = _ltSinceLastReport.inSeconds;
    if (seconds > 0) {
      sessionQueue.updateListeningTime(seconds);
      _ltSinceLastReport -= Duration(seconds: seconds);
    }
  }

  void _notify(PlaybackNotificationType type, {String? message, Object? data}) {
    var msg = PlaybackNotification(type, message: message, data: data);
    notifyChange(msg);
  }
}
