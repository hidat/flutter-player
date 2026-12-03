import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_player/interfaces/event_tracker_interface.dart';
import 'package:flutter_player/playback_engines/just_audio_engine.dart';
import 'package:flutter_player/playback_engines/playback_types.dart';
import 'package:flutter_player/services/event_tracker_service.dart';
import 'package:flutter_player/services/instance_service.dart';
import 'package:flutter_player/services/playback_progress_monitor.dart';
import 'package:flutter_player/services/playback_session_queue.dart';
import 'package:flutter_player/services/station_service.dart';

import '../entities/mix.dart';
import '../entities/sessions/content_to_play.dart';
import '../entities/sessions/items_to_play.dart';

class PlaybackService {
  // Singleton
  PlaybackService._internal();


  static final PlaybackService _singleton = PlaybackService._internal();

  factory PlaybackService() {
    return _singleton;
  }

  var _isLoaded = false;
  var _isLoading = false;
  final _stationService = StationService();
  final _instanceService = InstanceService();
  final _playerEngine = JustAudioEngine();
  final _eventTrackerService = EventTrackerService();
  PlaybackSessionQueue? _sessionQueue;
  PlaybackProgressMonitor? _progressMonitor;

  ContentToPlay? get currentContentPlaying => _sessionQueue?.currentContentPlaying;
  MediaToPlay? get currentItemPlaying => _sessionQueue?.currentItemPlaying;
  Mix? get currentMix => _sessionQueue?.currentMix;
  List<Mix>? get relatedMixes => _sessionQueue?.relatedMixes;

  final _notificationController =
      StreamController<PlaybackNotification>.broadcast();

  /// Notices for the UI from the session queue and the progress monitor.
  Stream<PlaybackNotification> get playbackNotifications =>
      _notificationController.stream;

  /// Loads the current sessionId from preferences
  Future<void> load() async {
    if (!(_isLoaded || _isLoading)) {
      _isLoaded = false;
      _isLoading = true;
      if (_instanceService.instanceId != null) {
        var sessionQueue = PlaybackSessionQueue(
          _stationService.stationId,
          _instanceService.instanceId!,
          _playerEngine,
          _eventTrackerService,
          _handleNotification,
          defaultAutoPlayMode: _stationService.defaultAutoPlayMode,
        );
        await sessionQueue.load();
        var progressMonitor =
            PlaybackProgressMonitor(_playerEngine, sessionQueue, _handleNotification);
        _sessionQueue = sessionQueue;
        _progressMonitor = progressMonitor;
      } else {
        throw StateError(
          'Playback Service loaded before instance loaded/created!',
        );
      }
      _isLoaded = true;
      _isLoading = false;
    }
  }

  /// Starts playing [mix]. [eventSource] says what started it, for the event
  /// tracker.
  ///
  /// Returns true once the mix's content is queued and playback has started.
  Future<bool> playMix(Mix mix, {String eventSource = 'player'}) async {
    debugPrint('Starting playback of ${mix.safeName}');
    assert(_isLoaded);
    return _sessionQueue!
        .playMix(mix, EventTrackerContext(eventSource: eventSource));
  }

  /********** Player Control **************************************************/




  /// Handle Playback Notifications
  ///
  /// This does two things:
  ///  * Broadcasts the notification to anybody that is listening on
  _handleNotification(PlaybackNotification notification) {
    if (notification.type == PlaybackNotificationType.contentItemChanged ||
    notification.type == PlaybackNotificationType.mixStarted) {
      _updateNowPlaying();
    }
    _notificationController.add(notification);
    if (notification.type != PlaybackNotificationType.contentItemChanged ) {
      debugPrint("${notification.type} - ${notification.message}");
    }
  }

  /// Update Now Playing
  ///
  /// Use this to update a timeline service, or????
  void _updateNowPlaying() {
    var mix = _sessionQueue!.currentMix;
    var contentItem = _sessionQueue!.currentContentPlaying;
    var content = contentItem?.content;
    if (mix != null && content != null) {
      var cn = content.name ?? '';
      if (cn.isNotEmpty) {
        cn += ' -by- ';
      }
      var pn = content.performerName;
      if (pn != null && pn.isNotEmpty) {
          cn += pn;
      }
      debugPrint('Playing ${mix.safeName}: $cn');
    }
  }

  /// Stops listening to the engine and releases the session queue.
  void dispose() {
    _progressMonitor?.dispose();
    _sessionQueue?.dispose();
    _playerEngine.dispose();
    _progressMonitor = null;
    _sessionQueue = null;

  }

  /********** Helpers *********************************************************/
}
