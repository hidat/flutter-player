
import '../../resources/api/resource.dart';

/// Segments are the smallest piece of content that the user can play.
/// Originally the segment encompassed several media files (the music file,
/// plus one or more mic breaks), but since we have switched to just hour by
/// hour media files, there is pretty much a one-to-one relationship between
/// a segment and a media item.
///
/// `segmentType` is one of the `SegmentType` values and `licensingKlass` is
/// `Dmca` or `Direct`.
class Segment(final String uid, {
  var String? segmentType,
  var String? licensingKlass,
  var DateTime? broadcastedAt,
  var int? duration,
  var int? hourInShow,
  var String? name,
}) {
  factory Segment.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    if (uid != null) {
      return Segment(uid).loadFromJson(json);
    }
    throw FormatException('No UID provided for Segment');
  }

  Segment loadFromJson(Map<String, Object?> json) {
    segmentType = json['segment_type'] as String?;
    licensingKlass = json['licensing_klass'] as String?;
    broadcastedAt = ApiResource.parseDate(json['broadcasted_at']);
    duration = json['duration'] as int?;
    hourInShow = json['hour_in_show'] as int?;
    name = json['name'] as String?;
    return this;
  }
}
