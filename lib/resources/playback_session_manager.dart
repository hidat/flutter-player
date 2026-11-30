import 'package:flutter_player/entities/sessions/player_session.dart';
import 'package:flutter_player/resources/api/api_config.dart';
import 'package:flutter_player/resources/api/resource_endpoint.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter_timezone/timezone_info.dart';

class PlaybackSessionManager(ApiConfig apiConfig)
    extends ResourceEndpoint<PlayerSession> {
  this : super(apiConfig, PlayerSession.new, 'sessions', defaultIncludes: 'items_to_play,current_path,current_state,skip_status');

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
    return postOne(payload);
  }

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
    return putOne(payload, prePath: sessionId);
  }

}
