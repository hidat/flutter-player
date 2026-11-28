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

  final _rootPath = apiConfig.rootPath;
  final _jsonIdField = apiConfig.jsonIdField ?? 'uid';


  /// Get One
  ///
  /// Retrieves a single entity from the server.
  /// Returns the decoded object or null if not found.
  Future<T?> getOne(
    String? uid, {
    String? includes,
    Object? prePath,
    Object? postPath,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
  }) async {
    final List<String> pathSegments = buildResourcePath(
      uid,
      prePath: prePath,
      postPath: postPath,
    );
    var qp = queryParams;
    var includeHash = buildIncludes(includes);
    if (includeHash != null) {
      if (qp == null) {
        qp = includeHash;
      } else {
        qp.addAll(includeHash);
      }
    }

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
    Object itemOrHash, {
    String? includes,
    Object? prePath,
    Object? postPath,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
  }) async {
    final List<String> pathSegments = buildResourcePath(
      itemOrHash,
      prePath: prePath,
      postPath: postPath,
    );
    Map<String, dynamic>? jsonHash;
    if (itemOrHash is T) {
      jsonHash = itemOrHash.toJson();
    } else if (itemOrHash is Map<String, dynamic>) {
      jsonHash = itemOrHash;
    }
    if (jsonHash != null) {
      // Add includes to the body
      var includeHash = buildIncludes(includes);
      if (includeHash != null) {
        jsonHash.addAll(includeHash);
      }
      final apiEnvelope = await putJson(
        pathSegments,
        jsonHash,
        queryParams,
        headers,
      );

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
    Object itemOrHash, {
    String? includes,
    Object? prePath,
    Object? postPath,
    Map<String, dynamic>? queryParams,
    Map<String, String>? headers,
  }) async {
    final List<String> pathSegments = this.buildResourcePath(
      null,
      prePath: prePath,
      postPath: postPath,
    );
    Map<String, dynamic>? jsonHash;
    if (itemOrHash is T) {
      jsonHash = itemOrHash.toJson();
    } else if (itemOrHash is Map<String, dynamic>) {
      jsonHash = itemOrHash;
    }
    if (jsonHash != null) {
      // Add includes to the body
      var includeHash = buildIncludes(includes);
      if (includeHash != null) {
        jsonHash.addAll(includeHash);
      }
      final apiEnvelope = await postJson(
        pathSegments,
        jsonHash,
        queryParams,
        headers,
      );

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
    var uid = json[_jsonIdField] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = creator(uid, status);
      item.loadFromJson(json);
      return item;
    }

    throw FormatException('Unable to parse resource: $_jsonIdField - $json');
  }

  /// Build the path for the given resource.
  ///
  /// [itemOrId] Either a resource, or the string/int id of the resource.
  /// [prePath] Segments to be added before the id.
  /// [postPath] Segments to be added after the id.
  List<String> buildResourcePath(
    Object? itemOrId, {
    Object? prePath,
    Object? postPath,
  }) {
    final List<String> pathSegments = [];
    if (_rootPath != null) {
      pathSegments.addAll(buildPathSegments(_rootPath!));
    }
    pathSegments.add(resourceEndpoint);
    if (prePath != null) {
      if (prePath is String) {
        pathSegments.add(prePath);
      } else if (prePath is List<String>) {
        pathSegments.addAll(prePath);
      }
    }
    if (itemOrId != null) {
      if (itemOrId is ApiResource) {
        pathSegments.add(itemOrId.uid);
      } else if (itemOrId is String) {
        pathSegments.add(itemOrId);
      } else if (itemOrId is int) {
        pathSegments.add(itemOrId.toString());
      //} else {
      //  throw FormatException('Invalid itemOrId while building resource path!');
      }
    }
    if (postPath != null) {
      if (postPath is String) {
        pathSegments.add(postPath);
      } else if (postPath is List<String>) {
        pathSegments.addAll(postPath);
      }
    }
    return pathSegments;
  }

  /// Returns a hash of the includes, which can be added to the query params (get)
  /// or to the body (put/post)
  Map<String, String>? buildIncludes(String? includes) {
    String? iVal;
    if (includes != null) {
      if (includes.isNotEmpty) {
        iVal = includes;
      }
    } else if (this.defaultIncludes != null) {
      iVal = defaultIncludes;
    }

    if (iVal != null) {
      return ({'includes': iVal});
    }

    return null;
  }
}
