import 'package:flutter_player/interfaces/splixer_types.dart';
import 'package:flutter_player/resources/api/resource.dart';

import 'program.dart';
import 'show.dart';
import 'banded_entity.dart';
import 'host.dart';

class Mix(
  super.uid,
  super.status, {
  var String? shortCode,
  var String? urlStub,
  var String? steerableTagLine,
  var String? categoryCode,
  var String? mediaType,
  var String? hostName,
  var String? sourceType,
  var bool hasPlaylist = true,
  var bool displayShow = true,
  var bool displayHost = true,
  var int priority = 100,
  var int duration = 0,
  var DateTime? broadcastedAt,
  var Host? host,
  var Program? program,
  var Show? show,
}) extends BrandedEntity {
  factory Mix.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = Mix(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse Mix');
  }

  @override
  Mix loadFromJson(Map<String, Object?> json) {
    urlStub = json['url_stub'] as String?;
    shortCode = json['short_code'] as String?;
    steerableTagLine = json['steerable_tag_line'] as String?;
    categoryCode = json['category_code'] as String?;
    mediaType = json['media_type'] as String?;
    hostName = json['host_name'] as String?;
    sourceType = json['source_type'] as String?;
    broadcastedAt = ApiResource.parseDate(json['broadcasted_at']);

    // Properties with defaults
    displayHost = json['display_host'] as bool? ?? true;
    displayShow = json['display_show'] as bool? ?? true;
    hasPlaylist = json['has_playlist'] as bool? ?? true;
    priority = json['priority'] as int? ?? 100;
    duration = json['duration'] as int? ?? 0;

    // Add Brandable fields
    addBrandingFromJson(json);

    // Related entities
    var rawProgram = json['_program'] as Map<String, Object?>?;
    if (rawProgram != null) {
      program = Program.fromJson(rawProgram);
    }
    var rawHost = json['_host'] as Map<String, Object?>?;
    if (rawHost != null) {
      host = Host.fromJson(rawHost);
    }
    var rawShow = json['_show'] as Map<String, Object?>?;
    if (rawShow != null) {
      show = Show.fromJson(rawShow);
    }
    return this;
  }

  @override
  Map<String, Object?> toJson() => {
    'uid': uid,
    'status': status,
    ...brandingToJson(),
    'url_stub': urlStub,
    'short_code': shortCode,
    'steerable_tag_line': steerableTagLine,
    'category_code': categoryCode,
    'media_type': mediaType,
    'host_name': hostName,
    'source_type': sourceType,
    'broadcasted_at': broadcastedAt?.toIso8601String(),
    'display_host': displayHost,
    'display_show': displayShow,
    'has_playlist': hasPlaylist,
    'priority': priority,
    'duration': duration,
    //'_program': program?.toJson(),
    //'_host': host?.toJson(),
    //'_show': show?.toJson(),
  };

  /// Parses and returns the list of mixes from the JSON Hash
  static List<Mix> addListFromJson(List<dynamic>? rawList) {
    List<Mix> items = [];
    if (rawList != null && rawList.isNotEmpty) {
      for (var rp in rawList) {
        items.add(Mix.fromJson(rp));
      }
    }
    return (items);
  }

  /// Returns true if this is a broadcast archive mix
  bool get isBroadcastArchive {
    return mediaType != null && mediaType == MixMediaType.broadcastArchive;
  }
}
