import '../player_entity.dart';
import 'profile_settings.dart';

class   ListenerProfile(super.uid, super.status, {
  var String? listenerId,
  var String? name,
  var String? email,
  var String? imageUrl,
  var ProfileSettings? settings
})
    extends PlayerEntity {
  factory ListenerProfile.fromJson(Map<String, Object?> json) {
    var uid = json['id'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = ListenerProfile(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse Instance');
  }

  @override
  ListenerProfile loadFromJson(Map<String, Object?> json) {
    listenerId = json['listenerId'] as String?;
    name = json['name'] as String?;
    email = json['email'] as String?;
    imageUrl = json['imageUrl'] as String?;
    var s = json['settings'] as Map<String, Object?>?;
    settings = s != null ? ProfileSettings.fromJson(s) : null;
    return this;
  }

  @override
  Map<String, Object?> toJson() => {
    'uid': uid,
    'status': status,
    'listener_id': listenerId,
    'name': name,
    'email': email,
    'image_url': imageUrl,
    'settings': settings?.toJson(),
  };
}
