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

  /// Sends the given item to the given api endpoint
  /// If NO resourcePath is given, then the item's 'uid' will be appended to the API path,
  /// else it is assumed that the resourcePath already contains the resource's UID.
  /// @TODO: We can do better than that....
  Future<T?> putOne(
    Object? resourcePath,
    Object itemOrHash, {
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
  }) async {
    final List<String> pathSegments = [];
    if (rootPath != null) {
      pathSegments.addAll(buildPathSegments(rootPath!));
    }
    pathSegments.add(resourceEndpoint);
    if (resourcePath != null) {
      pathSegments.addAll(buildPathSegments(resourcePath));
    } else if (itemOrHash is T) {
      pathSegments.add(itemOrHash.uid);
    }
    var qp = queryParams;
    if (qp == null && defaultIncludes != null) {
      qp = {'includes': defaultIncludes};
    } else if (qp != null && qp['includes'] == null) {
      qp['includes'] = defaultIncludes;
    }
    Map<String, dynamic>? jsonHash;
    if (itemOrHash is T) {
      jsonHash = itemOrHash.toJson();
    } else if (itemOrHash is Map<String, dynamic>) {
      jsonHash = itemOrHash;
    }
    if (jsonHash != null) {
      final apiEnvelope = await putJson(pathSegments, jsonHash, qp, headers);

      var jsonItem = apiEnvelope.firstItem();
      if (jsonItem != null) {
        return buildItemFromJson(jsonItem);
      }
    }
    return null;
  }

  /// Sends the given item to the given api endpoint
  /// If resourcePath is given, it will be appended to the end of the resource's API path.
  Future<T?> postOne(
    Object? resourcePath,
    Object itemOrHash, {
    String? includes,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
  }) async {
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
    Map<String, dynamic>? jsonHash;
    if (itemOrHash is T) {
      jsonHash = itemOrHash.toJson();
    } else if (itemOrHash is Map<String, dynamic>) {
      jsonHash = itemOrHash;
    }
    if (jsonHash != null) {
      final apiEnvelope = await putJson(pathSegments, jsonHash, qp, headers);

      var jsonItem = apiEnvelope.firstItem();
      if (jsonItem != null) {
        return buildItemFromJson(jsonItem);
      }
    }
    return null;
  }

  /********** Helper functions ************************************************/

  /// Builds a resource from JSON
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
