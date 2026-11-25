import 'banded_entity.dart';
import 'host.dart';
import 'program.dart';

class Show(
  super.uid,
  super.status, {
  var String? shortCode,
  var String? urlStub,
  var String? hostName,
  var int priority = 100,
  var int duration = 0,
  var Host? host,
  var Program? program,
}) extends BrandedEntity {
  factory Show.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = Show(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse Show');
  }

  @override
  Show loadFromJson(Map<String, Object?> json) {
    urlStub = json['url_stub'] as String?;
    shortCode = json['short_code'] as String?;
    hostName = json['host_name'] as String?;

    // Properties with defaults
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
    return this;
  }

  @override
  Map<String, Object?> toJson() => {
    'uid': uid,
    'status': status,
    ...brandingToJson(),
    'url_stub': urlStub,
    'short_code': shortCode,
    'host_name': hostName,
    'priority': priority,
    'duration': duration,
    //'_program': program?.toJson(),
    //'_host': host?.toJson(),
  };

  /// Parses and returns the list of shows from the JSON Hash
  static List<Show> addListFromJson(List<dynamic>? rawList) {
    List<Show> items = [];
    if (rawList != null && rawList.isNotEmpty) {
      for (var rp in rawList) {
        items.add(Show.fromJson(rp));
      }
    }
    return (items);
  }
}
