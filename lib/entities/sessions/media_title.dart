import '../../resources/api/resource.dart';
import '../player_entity.dart';
import 'content_to_play.dart';

class MediaTitle(
  super.uid,
  super.status, {
  var int? seqNum,
  var double? audioOffset,
  var DateTime? broadcastedAt,
  var int duration = 0,
  var String? contentType,
  var ContentItem? content,
  var Map<String, Object?>? traits,
  var String? comment,
}) extends PlayerEntity {
  factory MediaTitle.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = MediaTitle(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse MediaTitle');
  }

  @override
  MediaTitle loadFromJson(Map<String, Object?> json) {
    broadcastedAt = ApiResource.parseDate(json['scheduledAt']);

    // Properties with defaults
    seqNum = json['seqNum'] as int? ?? 0;
    audioOffset = ApiResource.parseDouble(json['audioOffset']) ?? 0;
    duration = json['duration'] as int? ?? 0;
    contentType = json['contentType'] as String?;
    comment = json['comment'] as String?;
    traits = json['traits'] as Map<String, Object?>?;

    var rawContent = json['content'] as Map<String, Object?>?;
    content = rawContent != null ? ContentItem.fromJson(rawContent) : null;
    return this;
  }
}
