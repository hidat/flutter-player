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

  /// The branding fields, keyed as [addBrandingFromJson] reads them.
  Map<String, Object?> brandingToJson() => {
    'name': name,
    'tag_line': tagLine,
    'description': description,
    'image_url': imageUrl,
  };

  String get safeName {
    return name ?? 'Missing Name';
  }

  String get safeTagLine {
    return tagLine ?? '';
  }
}