
/// API Resource/Entity
///
/// Base class for a 'resource'.  A resource is required to have a unique id,
/// and we can perform CRUD operations on it.
/// For 'player' resources, we rely on the 'uid' to be the unique id.
/// We do this to reduce the threat from enumerations attacks, as the API is
/// not protected by auth.
abstract class ApiResource(final String uid, int? status)
{
  final int status = status ?? 100;

  /*
  Declare a 'fromJson' factory constructor for each class:
  factory ApiResource.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = ApiResource(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse Mix');
  }*/


  ApiResource loadFromJson(Map<String, Object?> json);
  Map<String, Object?> toJson();

  static DateTime? parseDate(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  static double? parseDouble(Object? value) => (value as num?)?.toDouble();

}