import '../../resources/api/resource.dart';

/// Content Item
///
/// The details/metadata about a piece of content. This is for display purposes.
/// (TypeScript `PlayerContentItem`.)
class ContentItem({
  var String? name,
  var String? performerName,
  var String? releaseName,
  var String? labelName,
  var String? releaseDate,
  var String? coverArtUrl,
  var String? comment,
  var String? contentType,
  var bool isDefault = false,
  var DateTime? broadcastedAt,
}) {
  factory ContentItem.fromJson(Map<String, Object?> json) =>
      ContentItem().loadFromJson(json);

  ContentItem loadFromJson(Map<String, Object?> json) {
    name = json['name'] as String?;
    performerName = json['performer_name'] as String?;
    releaseName = json['release_name'] as String?;
    labelName = json['label_name'] as String?;
    releaseDate = json['release_date'] as String?;
    coverArtUrl = json['cover_art_url'] as String?;
    comment = json['comment'] as String?;
    contentType = json['content_type'] as String?;

    // When was the item originally broadcasted at
    broadcastedAt = ApiResource.parseDate(json['broadcasted_at']);

    // Properties with defaults
    isDefault = json['default'] as bool? ?? false;
    return this;
  }
}

/// A piece of content within a [MediaToPlay], starting at [audioOffset].
class ContentToPlay(final String uid, {
  var int seqNum = 0,
  var DateTime? scheduledAt,
  var double audioOffset = 0,
  var ContentItem? content,
  // Non-persisted
  var DateTime? startedAt,
  var DateTime? finishedAt,
}) {
  factory ContentToPlay.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    if (uid != null) {
      return ContentToPlay(uid).loadFromJson(json);
    }
    throw FormatException('No UID provided for ContentToPlay');
  }

  ContentToPlay loadFromJson(Map<String, Object?> json) {
    scheduledAt = ApiResource.parseDate(json['scheduledAt']);

    // Properties with defaults
    seqNum = json['seqNum'] as int? ?? 0;
    audioOffset = ApiResource.parseDouble(json['audioOffset']) ?? 0;

    // Related entities
    var rawContent = json['content'] as Map<String, Object?>?;
    content = rawContent != null ? ContentItem.fromJson(rawContent) : null;
    return this;
  }

  static List<ContentToPlay> addListFromJson(List<dynamic>? rawList) =>
      rawList?.map((e) => ContentToPlay.fromJson(e)).toList() ?? [];
}
