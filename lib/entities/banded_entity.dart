import 'package:flutter_player/entities/player_entity.dart';

abstract class BrandedEntity (super.uid, super.status, {
  var String? name,
  var String? description,
  var String? tagLine,
  var String? imageUrl,
}) extends PlayerEntity {

  void addBrandingFromJson(Map<String, Object?> json) {
    name = json['name'] as String?;
    tagLine = json['tag_line'] as String?;
    description = json['description'] as String?;
    imageUrl = json['image_url'] as String?;
  }

  String get safeName {
    return name ?? 'Missing Name';
  }
}