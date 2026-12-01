import 'dart:async';

import 'package:flutter_player/interfaces/event_tracker_interface.dart';
import 'package:flutter_player/playback_engines/just_audio_engine.dart';
import 'package:flutter_player/playback_engines/playback_types.dart';
import 'package:flutter_player/services/event_tracker_service.dart';
import 'package:flutter_player/services/instance_service.dart';
import 'package:flutter_player/services/playback_progress_monitor.dart';
import 'package:flutter_player/services/playback_session_queue.dart';
import 'package:flutter_player/services/station_service.dart';

import '../entities/mix.dart';
import 'splixer_config.dart';

class PlaybackService {
  final _stationId = SplixerConfig().stationId;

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
  final _playbackEngine = JustAudioEngine();
  final _eventTrackerService = EventTrackerService();
  PlaybackSessionQueue? _sessionQueue;
  PlaybackProgressMonitor? _progressMonitor;

  final _notificationController =
      StreamController<PlaybackNotification>.broadcast();

  /// Notices for the UI from the session queue and the progress monitor.
  Stream<PlaybackNotification> get notifications =>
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
          _playbackEngine,
          _eventTrackerService,
          defaultAutoPlayMode: _stationService.defaultAutoPlayMode,
        );
        await sessionQueue.load();
        var progressMonitor =
            PlaybackProgressMonitor(_playbackEngine, sessionQueue);
        sessionQueue.notifications.listen(_notificationController.add);
        progressMonitor.notifications.listen(_notificationController.add);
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
    print('Starting playback of ${mix.safeName}');
    assert(_isLoaded);
    return _sessionQueue!
        .playMix(mix, EventTrackerContext(eventSource: eventSource));
  }

  /// Stops listening to the engine and releases the session queue.
  void dispose() {
    _progressMonitor?.dispose();
    _sessionQueue?.dispose();
    _progressMonitor = null;
    _sessionQueue = null;
  }

  /********** Helpers *********************************************************/
}
