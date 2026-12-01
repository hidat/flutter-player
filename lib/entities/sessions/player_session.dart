import 'package:flutter_player/entities/player_entity.dart';
import 'package:flutter_player/entities/sessions/items_to_play.dart';
import 'package:flutter_player/resources/api/resource.dart';

import '../mix.dart';

/// Values of [PlayerSession.sessionError]. Kept as raw ints, like the API.
abstract final class SessionErrors {
  static const sessionNotFound = 1; // Given session not found
  static const sessionInstanceMismatch = 2; // Session is not for the given instance
  static const mixNotFound = 3; // Could not find the given mix
  static const noContentAvailable = 10; // Loaded mix, but no content was available
  static const outOfContent = 11; // The current mix is out of content
}

//DEAD?
class LoadErrorInfo({
  var int required = 0,
  var int available = 0,
}) {}

class SkipStatus({
  var bool canSkip = false,
  var DateTime? canSkipAt,
  var int count = 0,
}) {
  factory SkipStatus.fromJson(Map<String, Object?> json) {
    var ss = SkipStatus();
    ss.canSkip = json['can_skip'] as bool? ?? false;
    ss.canSkipAt = ApiResource.parseDate(json['can_skip_at']);
    ss.count = json['count'] as int? ?? 0;
    return ss;
  }
}

class PlayerSession(
  super.uid,
  super.status, {
  var String? sessionId,
  var String? instanceId,
  var String? listenerId,
  //var String? sessionPathId,  //DEAD?
  var int? sessionError,
  var Mix? currentMix,
  var List<Mix>? relatedContent,
  var SkipStatus? skipStatus,
  var List<PlayerItemToPlay>? itemsToPlay,
}) extends PlayerEntity {
  factory PlayerSession.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = PlayerSession(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse Instance');
  }

  @override
  PlayerSession loadFromJson(Map<String, Object?> json) {
    sessionId = json['sessionId'] as String?;  // Also grabbed for the UID
    instanceId = json['instanceId'] as String?;
    listenerId = json['userId'] as String?;   //@TODO - change API???
    sessionError = json['sessionError'] as int?;  // One of SessionErrors
    var mix = json['_currentMix'] as Map<String, Object?>?;
    if (mix != null) {
      currentMix = Mix.fromJson(mix);
    }
    // Left null when absent, so callers can tell "not sent" from "none".
    var related = json['_relatedContent'] as List<dynamic>?;
    if (related != null) {
      relatedContent = Mix.addListFromJson(related);
    }
    var ss = json['_skipStatus'] as Map<String, Object?>?;
    if (ss != null) {
      skipStatus = SkipStatus.fromJson(ss);
    }
    var itpList = json['_itemsToPlay'] as List<dynamic>?;
    if (itpList != null) {
      itemsToPlay = PlayerItemToPlay.addListFromJson(itpList);
    }
    return this;
  }

  /// Excludes [listenerItems] and [recents], as lists are not serialized.
  /// '_profile' is assumed: [loadFromJson] does not read the profile yet.
  @override
  Map<String, Object?> toJson() => {'uid': uid};
}
