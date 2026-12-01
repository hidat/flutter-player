import 'package:flutter_player/entities/sessions/player_session.dart';
import 'package:flutter_player/playback_engines/just_audio_engine.dart';
import 'package:flutter_player/services/event_tracker_service.dart';
import 'package:flutter_player/services/instance_service.dart';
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
        _sessionQueue = sessionQueue;
      } else {
        throw StateError(
          'Playback Service loaded before instance loaded/created!',
        );
      }
      _isLoaded = true;
      _isLoading = false;
    }
  }

  Future<PlayerSession?> playMix(Mix mix) async {
    print('Starting playback of ${mix.safeName}');
    assert(_isLoaded);
    var session = await _sessionQueue!.playMix(mix);
    return session;
  }

  /********** Helpers *********************************************************/
}
