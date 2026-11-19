import '../resources/api/resource.dart';

/// Player Entity
///
/// Thin wrapper around a ApiResource, to give us a place to add anything that is player specific.
abstract class PlayerEntity (super.uid, super.status) extends ApiResource
{
}