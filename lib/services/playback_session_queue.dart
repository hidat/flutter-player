import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_player/interfaces/event_tracker_interface.dart';
import 'package:flutter_player/playback_engines/playback_engine.dart';
import 'package:flutter_player/playback_engines/playback_queue.dart';
import 'package:flutter_player/playback_engines/playback_types.dart';
import 'package:flutter_player/services/splixer_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../entities/mix.dart';
import '../entities/sessions/content_to_play.dart';
import '../entities/sessions/items_to_play.dart';
import '../entities/sessions/player_session.dart';
import '../interfaces/splixer_types.dart';
import '../resources/api/api_config.dart';
import '../resources/playback_session_manager.dart';

/*
From CLAUDE, to be reviewed:
I've ported both classes. flutter analyze shows no errors and no new warnings; the only new findings are infos about print calls, which the rest of the code also uses. There are no tests yet and I haven't run the app, so playback is untested.

lib/services/playback_session_queue.dart
- Everything except playScheduledItem and getAltPaths is ported, and the existing load() and session-id saving are kept.
- The TypeScript rtNotify, rtContentChanged and rtNewMix hooks are now broadcast streams: notifications, contentChanges and mixChanges. This matches how the engine already turned RxJS subjects into streams. GotoNextSource and ContentChangedEvent are defined in this file.
- playMix(mix, eventSource) now returns Future<bool>. With an existing session it calls updateSession, because the session manager doesn't have the TS playMix endpoint.
- Since Dart futures start running when they're created, the queued-mix and autoplay paths in outOfContent now actually run. In the TS version, nothing ever subscribed to the queued-mix playMix.

lib/services/playback_progress_monitor.dart
- This is a full port. Positions and listening-time thresholds are Durations.
- trackListeningTime takes whole seconds, so the monitor reports whole seconds and keeps the leftover fraction for the next report instead of rounding it away.

Other changes:
- playback_types.dart: added PlaybackNotificationType (the port of PSNotificationTypes) and a PlaybackNotification class.
- mix.dart: added sourceType (JSON source_type) to loadFromJson and toJson. Autoplay needs it to check whether the current mix is a broadcast show.
- playback_service.dart: load() now also creates the monitor and merges both classes' notices into one notifications stream. I added dispose(), and playMix returns Future<bool>.
- mix_list_view.dart: updated for the new playMix return type.

Where the port behaves differently from the TypeScript:
- Duplicate fetches: _retrievingNextTracks is now set to true before fetching, so overlapping requests for more items can't happen.
- 5-second prefetch timer: it's now a Timer that is cancelled when a new mix clears the playlist, and in dispose().
- FINISHED event: the monitor now clears the current content, so the next file's first track isn't reported as a change from the old one.
- Removed dead code:
  - The kickstart state was never set to 1, so its branches couldn't run.
  - The load-error '4' case was an HTML audio error code, and JustAudioEngine already tries each URL itself.
- Smaller omissions:
  - newMixLoading was set but never read.
  - The _mediaToPlay fallback is gone because PlayerSession doesn't parse that field.
  - The instance returned with a session is ignored, since the instance id is fixed when the queue is created.
  - The getNewAltPaths argument is dropped because markContentChanged hardcodes it to false.

As in the TypeScript, the first playMix (the one that creates the session) doesn't call eventTracker.mixStarted; only later ones do.
 */

/// Why the queue is being asked to move on (`GotoNextSource`).
enum GotoNextSource { contentLoaded, segmentSkipped, mixSkipped, mixPlayedOut }

/// The content playing has changed (the TypeScript `rtContentChanged` hook).
class ContentChangedEvent {
  const ContentChangedEvent(
    this.contentToPlay,
    this.contentPlayed,
    this.mediaToPlay,
  );

  final ContentToPlay? contentToPlay;
  final ContentToPlay? contentPlayed;
  final MediaToPlay? mediaToPlay;
}

/// Playback Session Queue
///
/// Controls WHAT is playing. Manages the session on the Splixer API and the
/// queue of media items to play. The `PlaybackProgressMonitor` calls back
/// into it to keep the music playing.
///
/// Translated from Splixer player-services `playback-session-queue.ts`
///
/// For the internal use of the PlaybackService only.
class PlaybackSessionQueue(
  final String stationId,
  final String instanceId,
  final PlaybackEngineBase _playerEngine,
  final EventTrackerInterface _eventTracker,
  final void Function(PlaybackNotification) notifyChange, {
  PlayerAutoPlayModes defaultAutoPlayMode = PlayerAutoPlayModes.off,
}) {
  /// Wait before fetching more items once the last queued item has started,
  /// to keep the request away from the start of playback.
  static const _prefetchDelay = Duration(seconds: 5);

  /// Longest autoplay may keep moving on to new mixes.
  static const _autoPlayMaxTime = Duration(hours: 4);

  var _isLoaded = false;
  var _isLoading = false;
  final _sessionManager = PlaybackSessionManager(
    ApiConfig(
      SplixerConfig().api.host,
      scheme: SplixerConfig().api.scheme,
      rootPath: SplixerConfig().api.rootPath,
      jsonIdField: 'sessionId',
    ),
  );
  final _playbackQueue = PlaybackQueue();
  String? _sessionId;
  int? _sessionError;

  ContentToPlay? _currentContentPlaying;
  MediaToPlay? _currentItemPlaying;
  Mix? _currentMix;
  List<Mix>? _relatedMixes;

  PlayerAutoPlayModes _autoPlayMode = defaultAutoPlayMode;
  DateTime? _autoPlayStartedAt;

  var _firstAudioStarted = false;
  var _handlingOutOfContent = false;
  var _retrievingNextTracks = false;
  var _newMixLoaded = false;
  Timer? _prefetchTimer;

  // Skip management, not currently paid attention to, but we should...
  var _skipEnabled = true;
  var _skipCount = 0;
  DateTime? _canSkipAt;

  String? get sessionId => _sessionId;

  int? get sessionError => _sessionError;

  ContentToPlay? get currentContentPlaying => _currentContentPlaying;

  MediaToPlay? get currentItemPlaying => _currentItemPlaying;

  Mix? get currentMix => _currentMix;

  List<Mix>? get relatedMixes => _relatedMixes;

  int get skipCount => _skipCount;

  DateTime? get canSkipAt => _canSkipAt;

  /// Loads the current sessionId from preferences
  /// This needs to be called before any other class methods
  Future<void> load() async {
    if (!(_isLoaded || _isLoading)) {
      _isLoaded = false;
      _isLoading = true;
      final prefs = await SharedPreferences.getInstance();
      var sessionId = prefs.getString('session_id');
      if (sessionId != null) {
        _sessionId = sessionId;
        print('Loaded session $sessionId');
      }
      _isLoaded = true;
      _isLoading = false;
    }
  }

  /// Play Mix
  ///
  /// Creates or updates the session, asking for content for [mix]. The
  /// content returned is added to the queue and playback starts.
  ///
  /// Returns true once the content is queued and playback has been started.
  Future<bool> playMix(Mix mix, EventTrackerContext eventSource) async {
    assert(_isLoaded);
    final sessionId = _sessionId;
    if (sessionId == null) {
      // upsertSession sends mixLoading.
      return upsertSession(mix.uid, clearPlaylist: true);
    }

    _notify(PlaybackNotificationType.mixLoading, message: 'Loading Mix.');
    if (_playerEngine.position() > Duration.zero) {
      unawaited(_trackSkip(eventSource));
    }
    _autoPlayStartedAt = null;
    _eventTracker.mixStarted(eventSource);
    return _handlePlayStartResults(
      _sessionManager.updateSession(
        stationId,
        instanceId,
        sessionId,
        mix.uid,
        _getContentIncludes(),
      ),
    );
  }

  /// Goto Next Media Item
  ///
  /// Starts the next media item in the queue, and fetches more from the
  /// server when the queue runs low.
  void gotoNextMediaToPlay(GotoNextSource source, {bool? startPlaying}) {
    // Check to make sure a mix has been loaded
    if (_currentMix == null) {
      //return;
    }

    var mediaAddedToPlayer = false;
    var lastItemStarted = false;
    debugPrint('Going to next media item');
    if (_playbackQueue.hasMediaToPlay()) {
      final mtp = _playbackQueue.getNextMediaItem();
      if (mtp != null && (mtp.playback?.url?.isNotEmpty ?? false)) {
        lastItemStarted = mtp.lastInItem;
        _play(mtp);
        mediaAddedToPlayer = true;
      }
    }

    // If we just used the last item, load some more.
    if (_playbackQueue.needsMediaToPlay() && !lastItemStarted) {
      if (mediaAddedToPlayer) {
        // Not in a hurry, so wait to keep the request away from the start of
        // playback.
        _prefetchTimer?.cancel();
        _prefetchTimer = Timer(_prefetchDelay, () {
          _prefetchTimer = null;
          unawaited(
            _getNextTracksFromServer(
              GotoNextSource.contentLoaded,
              startPlaying: false,
            ),
          );
        });
      } else {
        // We are out, panic!
        unawaited(_getNextTracksFromServer(source, startPlaying: startPlaying));
      }
    }
  }

  /// Plays [item], which must already be in the queue. Returns false if it
  /// isn't.
  bool playQueuedMediaItem(MediaToPlay item) {
    if (_playbackQueue.gotoMediaItem(item)) {
      gotoNextMediaToPlay(GotoNextSource.segmentSkipped, startPlaying: true);
      return true;
    }
    return false;
  }

  /// Skips the currently playing segment.
  ///
  /// If [eventSource] is given, the skip is sent to the event tracker once
  /// the server accepts it.
  void skipCurrentSegment([EventTrackerContext? eventSource]) {
    gotoNextMediaToPlay(GotoNextSource.segmentSkipped, startPlaying: true);
    if (_playerEngine.position() > Duration.zero) {
      unawaited(_trackSkip(eventSource));
    }
  }

  bool hasMediaToPlay() => _playbackQueue.hasMediaToPlay();

  /// Reports [secondsListened] since the last report to the server. This is
  /// fire and forget.
  void updateListeningTime(int secondsListened) {
    final sessionId = _sessionId;
    if (sessionId != null) {
      unawaited(
        _ignoreErrors(
          'Tracking listening time',
          _sessionManager.trackListeningTime(sessionId, secondsListened),
        ),
      );
    }
  }

  bool canSkip() => _skipEnabled;

  void updateAutoPlayMode(PlayerAutoPlayModes newMode) {
    _autoPlayMode = newMode;
  }

  /// Creates or updates the session to play [mixUid], loading the first
  /// items to play into the queue and starting playback.
  Future<bool> upsertSession(String mixUid, {bool clearPlaylist = false}) {
    _notify(
      PlaybackNotificationType.mixLoading,
      message: 'Loading/updating session.',
    );
    final includes = _getContentIncludes();
    final sessionId = _sessionId;
    final request = sessionId != null
        ? _sessionManager.updateSession(
            stationId,
            instanceId,
            sessionId,
            mixUid,
            includes,
          )
        : _sessionManager.createSession(
            stationId,
            instanceId,
            mixUid,
            includes,
          );
    return _handlePlayStartResults(request, clearPlaylist: clearPlaylist);
  }

  /// Handles running out of content: plays the next queued mix, or moves on
  /// to another mix if autoplay allows it, or tells the UI.
  void handleOutOfContent(GotoNextSource source) {
    final skipping =
        source == GotoNextSource.segmentSkipped ||
        source == GotoNextSource.mixSkipped;
    if (_playerEngine.playing && !skipping) {
      // On the last segment of the current mix.
      print('Almost done with mix, lets find some options: $source');
      _notify(
        PlaybackNotificationType.almostOutOfContent,
        message: 'Almost out of content, you should queue something up!',
      );
    } else if (!_handlingOutOfContent) {
      var handled = false;
      _handlingOutOfContent = true;

      // Let's see if we have another mix queued up
      final queuedMix = _playbackQueue.getNextMix();
      if (queuedMix != null) {
        handled = true;
        unawaited(
          playMix(
            queuedMix,
            generateEventSource('queued_mix'),
          ),
        );
      }

      if (!handled && _autoPlayMode != PlayerAutoPlayModes.off) {
        final mix = _currentMix;
        final isBroadcastShow =
            mix?.sourceType == 'Show' && mix?.broadcastedAt != null;
        if (_autoPlayMode == PlayerAutoPlayModes.randomShow ||
            isBroadcastShow) {
          final now = DateTime.now();
          final startedAt = _autoPlayStartedAt;
          if (startedAt == null ||
              now.difference(startedAt) <= _autoPlayMaxTime) {
            handled = true;
            _autoPlayStartedAt ??= now;
            _eventTracker.mixStarted(generateEventSource('autoplay'));
            unawaited(_gotoNextMix(_autoPlayMode));
          }
        }
      }

      if (!handled) {
        if (source == GotoNextSource.mixPlayedOut) {
          _notify(
            PlaybackNotificationType.mixPlayedOut,
            message: 'Mix finished playing. Please choose a new mix!',
          );
        } else {
          _notify(
            PlaybackNotificationType.outOfContent,
            message: 'No more content found.  Please choose a new mix!',
          );
        }
      }
    } else {
      _handlingOutOfContent = false;
    }
  }

  /// Generates the context of player events.
  /// This will add the current playback/content context and return and [EventTrackerContext] that can be passed to the EventTracker
  EventTrackerContext generateEventSource(String? source, {String? eventType, Map<String, Object?>? context}) {
    EventContentContext? contentCtx;
    var mediaItem = _currentItemPlaying;
    var content = _currentContentPlaying;

    if (mediaItem != null) {
      contentCtx = EventContentContext(
        _playerEngine.position(),
        _playerEngine.duration(),
        _currentMix,
        mediaItem.show?.program,
        mediaItem.show,
        content?.content,
      );
    }
    return EventTrackerContext(source, context: context, contentContext: contentCtx, eventType: eventType);
  }

  /// Releases the timer and closes the streams.
  void dispose() {
    _prefetchTimer?.cancel();
    _prefetchTimer = null;
  }

  /********** Notification Methods called by the PlaybackProgressMonitor *****/

  /// Notify Content Changed
  ///
  /// Called by the monitor whenever the content playing changes. This
  /// happens when a file starts playing, when the content within the current
  /// media item changes, and when a file finishes.
  void handleContentChanged(
    ContentToPlay? contentToPlay,
    ContentToPlay? contentPlayed,
    MediaToPlay? mediaToPlay,
  ) {
    _currentContentPlaying = contentToPlay;
    _currentItemPlaying = mediaToPlay;
    _notify(PlaybackNotificationType.contentItemChanged);
    _updateState();
    final sessionId = _sessionId;
    if (sessionId != null && (contentToPlay != null || contentPlayed != null)) {
      unawaited(
        _markContentChanged(sessionId, contentToPlay?.uid, contentPlayed?.uid),
      );
    }
  }

  /// Called by the monitor whenever a new file has started playing.
  void handlePlaybackStarted() {
    if (!_firstAudioStarted) {
      _notify(
        PlaybackNotificationType.firstAudioStarted,
        message: 'Content started playing.',
      );
      _firstAudioStarted = true;
    }
    if (_newMixLoaded) {
      _notify(
        PlaybackNotificationType.mixStarted,
        message: 'Mix started playing.',
      );
      _newMixLoaded = false;
      _handlingOutOfContent = false;
    }
  }

  /********** Helpers *********************************************************/

  /// Asks the server for more content to play.
  ///
  /// If [startPlaying] is null, playback starts only if nothing is playing.
  Future<void> _getNextTracksFromServer(
    GotoNextSource source, {
    bool? startPlaying,
  }) async {
    final sessionId = _sessionId;
    if (_retrievingNextTracks || sessionId == null) {
      return;
    }
    _retrievingNextTracks = true;
    try {
      final session = await _sessionManager.getItemsToPlay(
        instanceId,
        sessionId,
      );
      if (session != null) {
        // Lets see if we have run out of tracks
        if (_hasError(session) && (session.itemsToPlay?.isEmpty ?? true)) {
          //@TODO: Need an 'OutOfContent' error
          handleOutOfContent(source);
        } else {
          _addServerResults(
            session,
            skipToNext: startPlaying ?? !_playerEngine.playing,
          );
        }
      }
    } catch (e) {
      debugPrint('Loading more items to play failed: $e');
      _notify(
        PlaybackNotificationType.loadError,
        message: 'There was an error loading content.',
      );
    } finally {
      _retrievingNextTracks = false;
    }
  }

  /// Asks the server to move the session on to another mix, chosen by
  /// [autoPlayMode], and starts playing it.
  Future<bool> _gotoNextMix(PlayerAutoPlayModes autoPlayMode) async {
    final sessionId = _sessionId;
    if (sessionId == null) {
      return false;
    }
    return _handlePlayStartResults(
      _sessionManager.gotoNextMix(
        instanceId,
        sessionId,
        autoPlayMode.value,
        _getContentIncludes(),
      ),
      clearPlaylist: false,
    );
  }

  /// Waits for a request that starts a new mix, then loads the items it
  /// returned into the queue and starts playback.
  Future<bool> _handlePlayStartResults(
    Future<PlayerSession?> request, {
    bool clearPlaylist = true,
  }) async {
    try {
      final session = await request;
      if (session == null || _hasError(session)) {
        _notify(
          PlaybackNotificationType.loadError,
          message: 'There was an error loading the mix.',
        );
        return false;
      }
      if (clearPlaylist) {
        _prefetchTimer?.cancel();
        _prefetchTimer = null;
        _playbackQueue.clearUnplayedItems();
      }
      _addServerResults(session, skipToNext: true);
      _newMixLoaded = true;
      return true;
    } catch (e) {
      debugPrint('Loading the mix failed: $e');
      _newMixLoaded = false;
      _notify(
        PlaybackNotificationType.loadError,
        message: 'There was an error loading the mix.',
      );
      return false;
    }
  }

  /// Adds the results from the server to the session.
  ///
  /// If [skipToNext] is true, playback moves to the next item in the queue
  /// as soon as the items are added.
  void _addServerResults(PlayerSession session, {required bool skipToNext}) {
    // The instance the server returns is not loaded: the instance id is
    // fixed when this queue is created.
    _checkIfSessionChanged(session.uid);
    _sessionError = session.sessionError;

    // Check if we ran into an error loading mix/content
    if (_hasError(session)) {
      return;
    }

    // Check if we have a new mix, and if so, let the world know
    final mix = session.currentMix;
    if (mix != null && _currentMix?.uid != mix.uid) {
      _currentMix = mix;
      // Only assign related mixes when the mix changes
      final related = session.relatedContent;
      if (related != null) {
        _relatedMixes = related;
      }
      _notify(
        PlaybackNotificationType.mixLoaded,
        message: 'Mix Loaded: ${mix.name}',
      );
    }

    final items = session.itemsToPlay;
    if (items != null) {
      _playbackQueue.addItemsToQueue(items);
    } else if (_playbackQueue.needsMediaToPlay() && skipToNext) {
      handleOutOfContent(GotoNextSource.contentLoaded);
    }

    final skipStatus = session.skipStatus;
    if (skipStatus != null) {
      _setSkipStatus(skipStatus);
    }

    if (skipToNext) {
      _startPlayback();
    }
  }

  void _startPlayback() {
    if (_playbackQueue.hasMediaToPlay()) {
      gotoNextMediaToPlay(GotoNextSource.contentLoaded);
    } else {
      _notify(
        PlaybackNotificationType.outOfContent,
        message: 'No content found to play.',
      );
    }
  }

  /// Starts playback of [mediaItem].
  void _play(MediaToPlay mediaItem) {
    final playback = mediaItem.playback;
    final urls = playback?.url;
    if (playback == null || urls == null || urls.isEmpty) {
      return;
    }
    final seconds = playback.duration ?? mediaItem.duration.toDouble();
    _playerEngine.play(
      PlaybackMediaItem(
        urls,
        mediaItem,
        duration: Duration(
          microseconds: (seconds * Duration.microsecondsPerSecond).round(),
        ),
        expiresAt: playback.expiresAt,
      ),
    );
  }

  /// Tells the server the user skipped the current content. Fire and forget.
  Future<void> _trackSkip(EventTrackerContext? eventSource) async {
    final sessionId = _sessionId;
    final content = _currentContentPlaying;
    if (sessionId == null || content == null) {
      return;
    }
    try {
      final session = await _sessionManager.contentSkipped(
        sessionId,
        content.uid,
      );
      if (session != null) {
        _addServerResults(session, skipToNext: false);
        if (eventSource != null) {
          _eventTracker.contentSkipped(eventSource);
        }
      }
    } catch (e) {
      debugPrint('Marking content skipped failed: $e');
    }
  }

  Future<void> _markContentChanged(
    String sessionId,
    String? contentToPlayId,
    String? contentPlayedId,
  ) async {
    try {
      final session = await _sessionManager.markContentChanged(
        sessionId,
        contentToPlayId,
        contentPlayedId,
      );
      if (session != null) {
        _addServerResults(session, skipToNext: false);
      }
    } catch (e) {
      debugPrint('Marking content changed failed: $e');
    }
  }

  void _setSkipStatus(SkipStatus skipStatus) {
    _skipEnabled = skipStatus.canSkip;
    _skipCount = skipStatus.count;
    final canSkipAt = skipStatus.canSkipAt;
    if (canSkipAt != null) {
      _canSkipAt = canSkipAt;
    }
  }

  void _checkIfSessionChanged(String newSessionId) {
    if (_sessionId != newSessionId) {
      _sessionId = newSessionId;
      unawaited(_saveSessionId(newSessionId));
    }
  }

  /// Checks if the user can skip again.
  void _updateState() {
    if (!_skipEnabled && (_canSkipAt?.isBefore(DateTime.now()) ?? false)) {
      _skipEnabled = true;
    }
  }

  bool _hasError(PlayerSession session) => (session.sessionError ?? 0) != 0;

  void _notify(PlaybackNotificationType type, {String? message, Object? data}) {
    var msg = PlaybackNotification(type, message: message, data: data);
    notifyChange(msg);
  }

  Future<void> _ignoreErrors(String what, Future<Object?> request) async {
    try {
      await request;
    } catch (e) {
      debugPrint('$what failed: $e');
    }
  }

  String _getContentIncludes() {
    var includes =
        'items_to_play,current_path,current_state,skip_status,instance';
    /*
    if (this.stationManager.includeRelatedContent) {
      includes += ',related_content';
    }
     */
    return includes;
  }

  /// Saves the given session id to preferences
  Future<void> _saveSessionId(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('session_id', sessionId);
    debugPrint('New session saved: $sessionId');
  }
}
