import 'package:flutter_player/entities/sessions/player_session.dart';
import 'package:flutter_player/resources/api/api_config.dart';
import 'package:flutter_player/resources/api/resource_endpoint.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter_timezone/timezone_info.dart';

class PlaybackSessionManager(ApiConfig apiConfig)
    extends ResourceEndpoint<PlayerSession> {
  this : super(apiConfig, PlayerSession.new, 'sessions', defaultIncludes: 'items_to_play,current_path,current_state,skip_status');

  /// Create a new playback session
  Future<PlayerSession?> createSession(
      String stationId,
      String instanceId,
      String mixUid,
      String includes
      ) async {
    // Get the local timezone
    final now = DateTime.now();
    final TimezoneInfo currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var payload = {
      'station_id': stationId,
      'instance_id': instanceId,
      'tz': currentTimeZone.identifier,
      'tz_offset': now.timeZoneOffset.inMinutes,
      'update': {
        'mix_uid': mixUid,
        'mix_config': null,   // Treating as dead for now, may return as part of mix_constraints
      },
    };
    return postOne(payload, includes: includes);
  }

  /// Update the current playback session.
  ///
  /// NOTE: This could actually return a new session if the current session has expired
  Future<PlayerSession?> updateSession(
      String stationId,
      String instanceId,
      String sessionId,
      String mixUid,
      String includes
      ) async {
    // Get the local timezone
    final now = DateTime.now();
    final TimezoneInfo currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var payload = {
      'station_id': stationId,
      'instance_id': instanceId,
      'session_id': sessionId,
      'tz': currentTimeZone.identifier,
      'tz_offset': now.timeZoneOffset.inMinutes,
      'update': {
        'mix_uid': mixUid,
        'mix_config': null,   // Treating as dead for now, may return as part of mix_constraints
      },
    };
    return putOne(payload, prePath: sessionId, includes: includes);
  }

  /// Get Next Items to Play
  ///
  /// Asks the API for more items to play.  This could come from the current mix,
  /// or the next scheduled mix.
  /// @TODO: Why do we need the instance id?  Can this create a new session?
  Future<PlayerSession?> getItemsToPlay(
      String instanceId,
      String sessionId,
      ) async {
    var payload = {
      'instance_id': instanceId,
    };
    return putOne(payload, prePath: sessionId, postPath: 'get_next_items', includes: 'items_to_play');
  }

  /// Track Listening Time
  ///
  /// Informs the API that the listener has listened to the given number of seconds since
  /// the player last reported listening time.
  Future<PlayerSession?> trackListeningTime(
      String sessionId,
      int secondsListened
      ) async {
    var payload = {
      'seconds_listened': secondsListened,
    };
    return putOne(payload, prePath: sessionId, postPath: 'listen_time', includes: '');
  }

  /// Mark Content Played
  ///
  /// Informs the API that the content has changed
  Future<PlayerSession?> markContentChanged(
      String sessionId,
      String? contentToPlayId,
      String? contentPlayedId
      ) async {
    var payload = {
      'content_to_play_id': contentToPlayId,
      'content_played_id': contentPlayedId,
      'get_alt_paths': false,    // Not used anymore?
    };
    return putOne(payload, prePath: sessionId, postPath: 'content_changed', includes: '');
  }

  /// Mark Content Skipped
  Future<PlayerSession?> contentSkipped(
      String sessionId,
      String contentLogId
      ) async {
    var payload = {
      'content_log_id': contentLogId,
    };
    return putOne(payload, prePath: sessionId, postPath: 'content_skipped', includes: 'skip_status');
  }

  /// Go to Next Mix
  ///
  /// Asks the API to move the session on to another mix, chosen by
  /// [autoPlayMode] (a `PlayerAutoPlayModes` value). Used when the current
  /// mix runs out of content and nothing is queued.
  Future<PlayerSession?> gotoNextMix(
      String instanceId,
      String sessionId,
      int autoPlayMode,
      String includes
      ) async {
    // Get the local timezone
    final now = DateTime.now();
    final TimezoneInfo currentTimeZone = await FlutterTimezone.getLocalTimezone();
    var payload = {
      'instance_id': instanceId,
      'tz': currentTimeZone.identifier,
      'tz_offset': now.timeZoneOffset.inMinutes,
      'auto_mode': autoPlayMode,
    };
    return putOne(payload, prePath: sessionId, postPath: 'goto_next_mix', includes: includes);
  }

  /* Not implemented yet:
  getAltPaths(steeringMode: SteeringMode,count: number,instanceId?: Uuid,sessionId?: Uuid,): Observable<PlayerSession | undefined>
  playMix(instanceID: Uuid,sessionId: Uuid | undefined,mixUid: string | undefined,): Observable<PlayerSession>
  gotoScheduledItem(instanceID: string | undefined,sessionId: string,itemId: Uuid,): Observable<PlayerSession>
   */

}
