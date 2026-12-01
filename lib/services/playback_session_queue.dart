import 'package:flutter_player/interfaces/event_tracker_interface.dart';
import 'package:flutter_player/playback_engines/playback_queue.dart';
import 'package:flutter_player/playback_engines/playback_types.dart';
import 'package:flutter_player/services/splixer_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../entities/mix.dart';
import '../entities/sessions/player_session.dart';
import '../interfaces/player_types.dart';
import '../resources/api/api_config.dart';
import '../resources/playback_session_manager.dart';

class PlaybackSessionQueue (final String stationId, final String instanceId,
    final PlaybackEngineInterface playbackEngine,
    final EventTrackerInterface eventTracker,
    {var PlayerAutoPlayModes defaultAutoPlayMode = PlayerAutoPlayModes.off}) {
  var _isLoaded = false;
  var _isLoading = false;
  final _sessionManager = PlaybackSessionManager(ApiConfig(
      SplixerConfig().api.host, scheme: SplixerConfig().api.scheme,
      rootPath: SplixerConfig().api.rootPath,
      jsonIdField: 'sessionId'));
  final _playbackQueue = PlaybackQueue();
  String? _sessionId;

  /// Loads the current sessionId from preferences
  /// This needs to be called before any other class methods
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

  /// Play Mix
  ///
  /// Loads or updates the current session, asking for content for the given mix.
  /// The returned content is loaded into the PlaybackQueue, and then the AudioEngine
  /// is told to start playing the new content.
  Future<PlayerSession?> playMix(Mix mix) async {
    print('Starting playback of ${mix.safeName}');
    assert(_isLoaded);

    PlayerSession? session;
    var currentSessionId = _sessionId;
    var includes = _getContentIncludes();
    if (currentSessionId != null) {
      session = await _sessionManager.updateSession(stationId, instanceId, currentSessionId, mix.uid, includes);
    } else {
      session = await _sessionManager.createSession(stationId, instanceId, mix.uid, includes);
    }
    if (session != null) {
      _loadSession(session);
      var itemsToPlay = session.itemsToPlay;
      if (itemsToPlay != null && itemsToPlay.isNotEmpty) {
        var itp = itemsToPlay.first.getMediaToPlay().first;
        var urls = itp.playback?.url;
        if (urls != null) {
          var mi = PlaybackMediaItem(urls, itp, duration: Duration(seconds: itp.duration));
          playbackEngine.play(mi);
        }
      }
    }

    return session;
  }

  /********** Helpers *********************************************************/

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

  /// Saves the given session id to preferences
  Future<void> _saveSessionId(String sessionId) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('session_id', sessionId);
    print('New session saved: $sessionId');
  }


}