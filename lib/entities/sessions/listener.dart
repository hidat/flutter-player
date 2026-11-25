import 'package:flutter_player/entities/player_entity.dart';

class Listener(
  super.uid,
  super.status, {
  var String? name,
  var String? email,
  var String? imageUrl,
}) extends PlayerEntity {
  factory Listener.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = Listener(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse Listener');
  }

  @override
  Listener loadFromJson(Map<String, Object?> json) {
    name = json['name'] as String?;
    email = json['email'] as String?;
    imageUrl = json['image_url'] as String?;

    return this;
  }

  @override
  Map<String, Object?> toJson() => {
    'uid': uid,
    'status': status,
    'name': name,
    'email': email,
    'image_url': imageUrl,
  };
}
