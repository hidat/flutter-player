import 'banded_entity.dart';

class BrandedTag(
  super.uid,
  super.status, {
  var String? shortCode,
  var int priority = 100,
  var int duration = 0,
}) extends BrandedEntity {
  factory BrandedTag.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = BrandedTag(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse Branded Tag');
  }

  @override
  BrandedTag loadFromJson(Map<String, Object?> json) {
    return this;
  }
}
