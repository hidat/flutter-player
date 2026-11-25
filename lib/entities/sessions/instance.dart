import 'package:flutter_player/entities/mix.dart';
import 'package:flutter_player/entities/player_entity.dart';
import 'package:flutter_player/entities/sessions/listener_profile.dart';

import 'listener_item.dart';

class Instance(super.uid, super.status, {
  var String? listenerId,
  var ListenerProfile? profile,
  var List<ListenerItem>? listenerItems,
  var List<Mix>? recents,
})
    extends PlayerEntity {
  factory Instance.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = Instance(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse Instance');
  }

  @override
  Instance loadFromJson(Map<String, Object?> json) {
    listenerId = json['listener_id'] as String?;
    listenerItems = ListenerItem.addListFromJson(json['_listener_items'] as List<dynamic>?);
    recents = Mix.addListFromJson(json['_recents'] as List<dynamic>?);
    return this;
  }

  /// Excludes [listenerItems] and [recents], as lists are not serialized.
  /// '_profile' is assumed: [loadFromJson] does not read the profile yet.
  @override
  Map<String, Object?> toJson() => {
    'uid': uid,
    'status': status,
    'listener_id': listenerId,
    '_profile': profile?.toJson(),
  };
}
