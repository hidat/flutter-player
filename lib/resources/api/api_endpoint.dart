import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart';

import 'api_envelope.dart';

/// Base API endpoint manager
///
/// Provides both 'raw' CRUD access to an api, as well as a higher level interface
/// that deals with decoding the API Envelope and return JSON maps of the underlying data.
class ApiEndpoint(final String host, {
  var scheme = 'https'
}) {

  Future<String> getRaw(Object fullPath, String? responseType, Map<String, dynamic>? queryParams, Map<String, String>? headers) async {
    //final uri = Uri.https(serverUrl, pathList, queryParams);
    final uri = Uri(
      scheme: scheme,
      host: host,
      pathSegments: buildPathSegments(fullPath),
      queryParameters: queryParams
    );

    headers = headers ?? {};
    if (responseType != null) {
      headers['Accept'] = responseType;
    }
    final response = await get(uri, headers: headers);

    if (response.statusCode != 200) {
      throw HttpException('Failed to get resource');
    }

    return response.body;
  }

  /// Retrieves the given HUI envelope wrapped resource.  Pass in the full path to the resource endpoint.
  Future<ApiEnvelope> getJson(Object fullPath, Map<String, dynamic>? queryParams, Map<String, String>? headers) async {
    final rawBody = await getRaw(
        fullPath, 'application/json', queryParams, headers);
    return ApiEnvelope.fromJson(
        jsonDecode(rawBody) as Map<String, Object?>);
  }

  List<String> buildPathSegments(Object pathOrArray) {
    List<String> pathSegments = [];

    if (pathOrArray is int) {
      pathSegments.add(pathOrArray.toString());
    } else if (pathOrArray is String) {
      pathSegments.add(pathOrArray);
    } else if (pathOrArray is List) {
      pathSegments.addAll(pathOrArray as List<String>);
    }
    return pathSegments;
  }

}