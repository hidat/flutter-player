import 'package:flutter_player/entities/banded_entity.dart';
import 'package:flutter_player/entities/host.dart';
import 'package:flutter_player/entities/mix.dart';

class Program(
  super.uid,
  super.status, {
  var String? shortCode,
  var String? urlStub,
  var String? klass,
  var bool displayHost = true,
  var int priority = 100,
  var int duration = 0,
  var Host? host,
  var List<Mix>? mixes,
}) extends BrandedEntity {
  factory Program.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = Program(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse Program');
  }

  @override
  Program loadFromJson(Map<String, Object?> json) {
    urlStub = json['url_stub'] as String?;
    shortCode = json['short_code'] as String?;
    klass = json['klass'] as String?;

    // Properties with defaults
    var jDisplayHost = json['display_host'] as bool?;
    if (jDisplayHost != null) {
      displayHost = jDisplayHost;
    }
    var jPriority = json['priority'] as int?;
    if (jPriority != null) {
      priority = jPriority;
    }
    var jDuration = json['duration'] as int?;
    if (jDuration != null) {
      duration = jDuration;
    }

    // Add Brandable fields
    addBrandingFromJson(json);

    // Add includes

    final jHost = json['_host'] as Map<String, Object?>?;
    if (jHost != null) {
      host = Host.fromJson(jHost);
    }

    final jMixes = json['_mixes'] as List<dynamic>?;
    if (jMixes != null && jMixes.isNotEmpty) {
      mixes = Mix.addListFromJson(jMixes);
    }

    return this;
  }

  /// Excludes [mixes], as lists are not serialized.
  @override
  Map<String, Object?> toJson() => {
    'uid': uid,
    'status': status,
    ...brandingToJson(),
    'url_stub': urlStub,
    'short_code': shortCode,
    'klass': klass,
    'display_host': displayHost,
    'priority': priority,
    'duration': duration,
    //'_host': host?.toJson(),
  };

  /// Parses and returns the list of programs from the JSON Hash
  static List<Program> addListFromJson(List<dynamic>? rawList) {
    List<Program> items = [];
    if (rawList != null && rawList.isNotEmpty) {
      for (var rp in rawList) {
        items.add(Program.fromJson(rp));
      }
    }
    return (items);
  }
}
