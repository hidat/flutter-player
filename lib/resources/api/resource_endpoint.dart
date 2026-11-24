import 'package:flutter_player/resources/api/api_config.dart';
import 'package:flutter_player/resources/api/api_endpoint.dart';
import 'package:flutter_player/resources/api/resource.dart';

/// Resource API Endpoint
///
/// Extends the API Endpoint manager for a specific 'resource'.
/// Has knowledge of path to where the endpoint is on the server
class ResourceEndpoint<T extends ApiResource>(
  ApiConfig apiConfig,
  final T Function(String, int?) creator,
  final String resourceEndpoint, {
  var String? defaultIncludes,
}) extends ApiEndpoint {
  this : super(apiConfig.host, scheme: apiConfig.scheme);

  final rootPath = apiConfig.rootPath;

  /// Get One
  ///
  /// Retrieves a single entity from the server.
  /// Returns the decoded object or null if not found.
  Future<T?> getOne(
    Object? resourcePath, [
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
  ]) async {
    final List<String> pathSegments = [];
    if (rootPath != null) {
      pathSegments.addAll(buildPathSegments(rootPath!));
    }
    pathSegments.add(resourceEndpoint);
    if (resourcePath != null) {
      pathSegments.addAll(buildPathSegments(resourcePath));
    }
    var qp = queryParams;
    if (qp == null && defaultIncludes != null) {
      qp = {'includes': defaultIncludes};
    } else if (qp != null && qp['includes'] == null) {
      qp['includes'] = defaultIncludes;
    }
    final apiEnvelope = await getJson(pathSegments, qp, headers);

    var jsonItem = apiEnvelope.firstItem();
    if (jsonItem != null) {
      return buildItemFromJson(jsonItem);
    }
    return null;
  }

  T buildItemFromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = creator(uid, status);
      item.loadFromJson(json);
      return item;
    }

    throw FormatException('Unable to parse Resource');
  }
}
