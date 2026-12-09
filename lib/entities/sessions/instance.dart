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
    var jListenerItems = json['_listenerItems'] as List<dynamic>?;
    if (jListenerItems != null && jListenerItems.isNotEmpty) {
      listenerItems = ListenerItem.addListFromJson(jListenerItems);
    }
    var jRecents = json['_recents'] as List<dynamic>?;
    if (jRecents != null && jRecents.isNotEmpty) {
      recents = Mix.addListFromJson(jRecents);
    }
    var rawProfile = json['_profile'] as Map<String, Object?>?;
    if (rawProfile != null) {
      profile = ListenerProfile.fromJson(rawProfile);
    }
    return this;
  }

}
