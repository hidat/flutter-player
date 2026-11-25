import 'package:flutter_player/entities/branded_tag.dart';

import 'mix.dart';
import 'player_entity.dart';
import 'program.dart';
import 'host.dart';

class Station(
  super.uid,
  super.status, {
  var String? stationCode,
  var String? name,
  var String? tagLine,
  var String? description,
  var String? brandName,
  var String? websiteUrl,
  var String? timezone,
  var List<Program>? programs,
  var List<Host>? hosts,
  var List<Mix>? mixes,
  var List<Mix>? recentMixes,
  var List<Mix>? featuredMixes,
  var List<Mix>? genres,
      var List<BrandedTag>? curatedMixes,
}) extends PlayerEntity {
  factory Station.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = Station(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse Station');
  }

  @override
  Station loadFromJson(Map<String, Object?> json) {
    stationCode = json['station_code'] as String?;
    name = json['name'] as String?;
    tagLine = json['tag_line'] as String?;
    description = json['description'] as String?;
    brandName = json['brand_name'] as String?;
    websiteUrl = json['website_url'] as String?;
    timezone = json['timezone'] as String?;
    programs = Program.addListFromJson(json['programs'] as List<dynamic>?);
    hosts = Host.addListFromJson(json['hosts'] as List<dynamic>?);
    mixes = Mix.addListFromJson(json['mixes'] as List<dynamic>?);
    recentMixes = Mix.addListFromJson(json['recent_mixes'] as List<dynamic>?);
    featuredMixes = Mix.addListFromJson(
      json['featured_mixes'] as List<dynamic>?,
    );
    genres = Mix.addListFromJson(json['genres'] as List<dynamic>?);
    curatedMixes = BrandedTag.addListFromJson(json['mix_categories'] as List<dynamic>?);

    //@TODO mix_categories/branded tags
    return this;
  }

  /// Excludes the program, host, mix and tag lists, as lists are not serialized.
  @override
  Map<String, Object?> toJson() => {
    'uid': uid,
    'status': status,
    'station_code': stationCode,
    'name': name,
    'tag_line': tagLine,
    'description': description,
    'brand_name': brandName,
    'website_url': websiteUrl,
    'timezone': timezone,
  };
}
