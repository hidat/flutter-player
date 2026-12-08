import '../resources/api/resource.dart';

/// Player Entity
///
/// Thin wrapper around a ApiResource, to give us a place to add anything that is player specific.
abstract class PlayerEntity(super.uid, super.status) extends ApiResource {
  /// Default toJson, which simply throws as most entities can't be sent to the server.
  @override
  Map<String, Object?> toJson() {
    throw UnimplementedError('Entity can not be sent to the server!');
  }
}
