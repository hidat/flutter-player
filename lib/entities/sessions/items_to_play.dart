import '../../resources/api/resource.dart';
import '../host.dart';
import '../show.dart';
import 'content_to_play.dart';
import 'segment.dart';

// Items To Play classes.

// These are returned from the session end point and describe the media files and
// related content/metadata to be played.
// These are for consumption only, and are never sent back directly to the API.
//
// Originally translated by Claude from tunekats player-services `media-to-play.model.ts`.
//
// JSON keys follow the TypeScript `@Expose()` declarations. Where no name was
// given, class-transformer uses the property name as-is, so several keys here
// are camelCase (`seqNum`, `audioOffset`, `scheduledAt`, ...) rather than
// snake_case.


/// Information on an actual media item to play.
///
/// The List of URL strings is
/// one or more URL's to use to try and play the item, in priority order.
/// Think AAC file first, then MP3, then total old school OGG.
/// For the most part, going forward these will just be AAC/MP4's.
class PlaybackInfo({
  var int? mediaItemId,
  var double? duration,
  var DateTime? expiresAt,
  var List<String>? url,
}) {
  factory PlaybackInfo.fromJson(Map<String, Object?> json) =>
      PlaybackInfo().loadFromJson(json);

  /// Only `duration` and `url` are exposed by the API.
  PlaybackInfo loadFromJson(Map<String, Object?> json) {
    duration = ApiResource.parseDouble(json['duration']);
    mediaItemId = json['mediaItemId'] as int?;
    url = [];
    var urlJson = json['url'] as List<dynamic>?;
    if (urlJson != null && urlJson.isNotEmpty) {
      for(var jUrl in urlJson) {
        url!.add(jUrl as String);
      }
    }
    //url = (json['url'] as List<dynamic>?)?.map((e) => e.toString()).toList();
    return this;
  }
}


/// Base for anything that can be queued for playback.
/// This can range from a single MediaItem to a fully schedule show
/// consisting of multiple segments and media items.
abstract class PlayerItemToPlay(final String uid, {
  var String? type,
  var Host? host,
  var bool lastItem = false,
}) {
  Show? getShow();
  List<MediaToPlay> getMediaToPlay();

  PlayerItemToPlay loadFromJson(Map<String, Object?> json);

  /// Loads the fields shared by all items to play.
  void addItemFromJson(Map<String, Object?> json) {
    type = json['_type'] as String?;
    lastItem = json['lastItem'] as bool? ?? false;
    var rawHost = json['_host'] as Map<String, Object?>?;
    host = rawHost != null ? Host.fromJson(rawHost) : null;
  }

  static List<PlayerItemToPlay> addListFromJson(List<dynamic>? rawList) {
    List<PlayerItemToPlay> items = [];
    if (rawList != null && rawList.isNotEmpty) {
      for (var dJson in rawList) {
        var json = dJson as Map<String, Object?>;
        var type = json['_type'] as String?;
        var uid = json['uid'] as String?;
        if (type != null && uid != null) {
          if (type == 'MediaToPlay') {
            items.add(MediaToPlay(uid).loadFromJson(json));
          } else if (type == 'SegmentToPlay') {
            items.add(SegmentToPlay(uid).loadFromJson(json));
          } else if (type == 'ShowToPlay') {
            items.add(ShowToPlay(uid).loadFromJson(json));
          }
        }
      }
    }
    return items;
  }

}

/// A single playable media item, made up of one or more [ContentToPlay].
/// While the API could schedule a single MediaToPlay to be played (and this
/// may become more popular in the future...), currently the MediaToPlay will
/// be associated with a Segment.
class MediaToPlay extends PlayerItemToPlay {
  int seqNum = 0;
  int duration = 0;
  DateTime? scheduledAt;
  PlaybackInfo? playback;
  List<ContentToPlay> contents = [];
  Segment? segment;
  Show? show;

  // Non-persisted
  ContentToPlay? currentContentItem;
  ContentItem? currentContent;
  double currentContentStart = 0;
  double currentContentEnd = 0;

  PlayerItemToPlay? schedulingItem;
  bool firstInItem = false;
  bool lastInItem = false;

  MediaToPlay(super.uid);

  factory MediaToPlay.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    if (uid != null) {
      return  MediaToPlay(uid).loadFromJson(json);
    }
    throw FormatException('No UID provided for MediaToPlay');
  }

  @override
  MediaToPlay loadFromJson(Map<String, Object?> json) {
    addItemFromJson(json);
    scheduledAt = ApiResource.parseDate(json['scheduledAt']);

    // Properties with defaults
    seqNum = json['seqNum'] as int? ?? 0;
    duration = json['duration'] as int? ?? 0;

    // Related entities
    var rawPlayback = json['playback'] as Map<String, Object?>?;
    playback = rawPlayback != null ? PlaybackInfo.fromJson(rawPlayback) : null;
    contents = ContentToPlay.addListFromJson(json['contents'] as List<dynamic>?);
    var rawSegment = json['_segment'] as Map<String, Object?>?;
    segment = rawSegment != null ? Segment.fromJson(rawSegment) : null;
    var rawShow = json['_show'] as Map<String, Object?>?;
    show = rawShow != null ? Show.fromJson(rawShow) : null;
    return this;
  }

  static List<MediaToPlay> addListFromJson(List<dynamic>? rawList) =>
      rawList?.map((e) => MediaToPlay.fromJson(e)).toList() ?? [];

  @override
  Show? getShow() => show;

  @override
  List<MediaToPlay> getMediaToPlay() => [this];

  /// Returns the content playing at [position] (seconds into the media).
  ///
  /// The last lookup is cached in [currentContentItem], [currentContent],
  /// [currentContentStart] and [currentContentEnd] unless
  /// [assignCurrentContent] is false.
  ContentToPlay? getContentPlayingAt(
    double position, {
    bool assignCurrentContent = true,
  }) {
    if (position == 0 || position.isNaN || contents.isEmpty) {
      return null;
    }

    if (position >= currentContentEnd || position < currentContentStart) {
      ContentToPlay? bestCtp;
      double? endsAt;
      for (var ctp in contents) {
        if (ctp.audioOffset > position) {
          endsAt = ctp.audioOffset;
          break;
        }
        bestCtp = ctp;
      }

      if (bestCtp != null && assignCurrentContent) {
        currentContentItem = bestCtp;
        currentContent = bestCtp.content;
        currentContentStart = bestCtp.audioOffset;
        currentContentEnd =
            endsAt ?? playback?.duration ?? currentContentStart;
      }

      return bestCtp;
    }
    return currentContentItem;
  }
}

/// A single segment and  related media items to be played which the API
/// has scheduled for playback.
class SegmentToPlay extends PlayerItemToPlay {
  Segment? segment;
  List<MediaToPlay> mediaToPlay = [];
  Show? show;

  SegmentToPlay(super.uid);

  factory SegmentToPlay.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    if (uid != null) {
      return SegmentToPlay(uid).loadFromJson(json);
    }
    throw FormatException('No UID provided for SegmentToPlay');
  }

  @override
  SegmentToPlay loadFromJson(Map<String, Object?> json) {
    addItemFromJson(json);
    var rawSegment = json['segment'] as Map<String, Object?>?;
    segment = rawSegment != null ? Segment.fromJson(rawSegment) : null;
    mediaToPlay =
        MediaToPlay.addListFromJson(json['mediaToPlay'] as List<dynamic>?);
    var rawShow = json['_show'] as Map<String, Object?>?;
    show = rawShow != null ? Show.fromJson(rawShow) : null;
    return this;
  }

  static List<SegmentToPlay> addListFromJson(List<dynamic>? rawList) =>
      rawList?.map((e) => SegmentToPlay.fromJson(e)).toList() ?? [];

  @override
  Show? getShow() => show;

  @override
  List<MediaToPlay> getMediaToPlay() => mediaToPlay;
}

/// A complete show and the segments within it which the API has scheduled
/// for playback.
class ShowToPlay extends PlayerItemToPlay {
  Show? show;
  List<SegmentToPlay> segmentsToPlay = [];

  ShowToPlay(super.uid);

  factory ShowToPlay.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    if (uid != null) {
      ShowToPlay(uid).loadFromJson(json);
    }
    throw FormatException('No UID provided for ShowToPlay');
  }

  @override
  ShowToPlay loadFromJson(Map<String, Object?> json) {
    addItemFromJson(json);
    var rawShow = json['show'] as Map<String, Object?>?;
    show = rawShow != null ? Show.fromJson(rawShow) : null;
    segmentsToPlay =
        SegmentToPlay.addListFromJson(json['segmentsToPlay'] as List<dynamic>?);
    return this;
  }

  static List<ShowToPlay> addListFromJson(List<dynamic>? rawList) =>
      rawList?.map((e) => ShowToPlay.fromJson(e)).toList() ?? [];

  @override
  Show? getShow() => show;

  @override
  List<MediaToPlay> getMediaToPlay() => [
    for (var stp in segmentsToPlay) ...stp.getMediaToPlay(),
  ];
}
