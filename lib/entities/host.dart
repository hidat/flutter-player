import 'banded_entity.dart';
import 'mix.dart';

class Host(
  super.uid,
  super.status, {
  var String? airName,
  var int priority = 100,
  var int duration = 0,
  var List<Mix>? mixes,
}) extends BrandedEntity {
  factory Host.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = Host(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse Mix');
  }

  @override
  Host loadFromJson(Map<String, Object?> json) {
      airName = json['air_name'] as String?;

      // Properties with defaults
      var priority = json['priority'] as int?;
      var duration = json['duration'] as int?;
      if (priority != null) {
        this.priority = priority;
      }
      if (duration != null) {
        this.duration = duration;
      }

      addBrandingFromJson(json);

      // Add includes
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
    'air_name': airName,
    'priority': priority,
    'duration': duration,
  };

  /// Parses and returns the list of hosts from the JSON Hash
  static List<Host> addListFromJson(List<dynamic>? rawList) {
    List<Host> items = [];
    if (rawList != null && rawList.isNotEmpty) {
      for (var rp in rawList) {
        items.add(Host.fromJson(rp));
      }
    }
    return (items);
  }
}
