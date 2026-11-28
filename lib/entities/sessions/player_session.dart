import 'package:flutter_player/entities/player_entity.dart';
import 'package:flutter_player/entities/sessions/items_to_play.dart';
import 'package:flutter_player/resources/api/resource.dart';

import '../mix.dart';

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
  var Mix? currentMix,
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
    var mix = json['_currentMix'] as Map<String, Object?>?;
    if (mix != null) {
      currentMix = Mix.fromJson(mix);
    }
    var ss = json['_skipStatus'] as Map<String, Object?>?;
    if (ss != null) {
      skipStatus = SkipStatus.fromJson(ss);
    }
    var itpList = json['_itemsToPlay'] as List<Map<String, Object?>>?;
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
