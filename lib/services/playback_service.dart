
import 'package:flutter_player/entities/sessions/player_session.dart';
import 'package:flutter_player/playback_engines/just_audio_engine.dart';
import 'package:flutter_player/playback_engines/playback_types.dart';
import 'package:flutter_player/resources/api/api_config.dart';
import 'package:flutter_player/resources/playback_session_manager.dart';
import 'package:flutter_player/services/instance_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../entities/mix.dart';
import 'splixer_config.dart';

class PlaybackService {
  final _stationId = SplixerConfig().stationId;

  // Singleton
  var _isLoaded = false;
  var _isLoading = false;
  PlaybackService._internal();
  static final PlaybackService _singleton = PlaybackService._internal();
  factory PlaybackService() {
    return _singleton;
  }

  final _instanceService = InstanceService();
  final _sessionManager = PlaybackSessionManager(ApiConfig(SplixerConfig().api.host, scheme: SplixerConfig().api.scheme, rootPath: SplixerConfig().api.rootPath, jsonIdField: 'sessionId'));
  final _playbackEngine = JustAudioEngine();
  String? _sessionId;

  /// Loads the current sessionId from preferences
  Future<void> load() async {
    if (! (_isLoaded || _isLoading)) {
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

  /// Saves the given session id to preferences
  Future<void> _saveSessionId(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('session_id', sessionId);
    print('New session saved: $sessionId');
  }


  Future<PlayerSession?> playMix(Mix mix) async {
    print('Starting playback of   ${mix.safeName}');
    PlayerSession? session;
    var instanceId = _instanceService.instanceId;
    if (instanceId == null) {
      throw StateError('Instance ID is null in playMix, this should not happen!');
    }

    var currentSessionId = _sessionId;
    var includes = _getContentIncludes();
    if (currentSessionId != null) {
      session = await _sessionManager.updateSession(_stationId, instanceId, currentSessionId, mix.uid, includes);
    } else {
      session = await _sessionManager.createSession(_stationId, instanceId, mix.uid, includes);
    }
    if (session != null) {
      _loadSession(session);
      var itemsToPlay = session.itemsToPlay;
      if (itemsToPlay != null && itemsToPlay.isNotEmpty) {
        var itp = itemsToPlay.first.getMediaToPlay().first;
        var urls = itp.playback?.url;
        if (urls != null) {
          var mi = PlaybackMediaItem(urls, itp, duration: Duration(seconds: itp.duration));
          _playbackEngine.play(mi);
        }
      }
    }

    return session;
  }

  /// Loads the session into the service
  ///
  /// * Checks to see if this is a new or changed session id and saves it
  /// * If content is included, add's it to the internal queue so the playback service to start playing it?
  Future<void> _loadSession(PlayerSession session) async {
    if (_sessionId == null || session.uid != _sessionId) {
      _sessionId = session.uid;
      await _saveSessionId(session.uid);
    }
    if (session.itemsToPlay != null) {

    }
  }

  String _getContentIncludes() {
    var includes = 'items_to_play,current_path,current_state,skip_status,instance';
    /*
    if (this.stationManager.includeRelatedContent) {
      includes += ',related_content';
    }
     */
    return includes;
  }
}