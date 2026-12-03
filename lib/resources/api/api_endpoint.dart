import 'dart:convert';
import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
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
    //debugPrint('Getting $uri');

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

  /// Put Raw
  Future<String> putRaw(Object fullPath, Object payload,  String? contentType, String? responseType, Map<String, dynamic>? queryParams, Map<String, String>? headers) async {
    final uri = Uri(
        scheme: scheme,
        host: host,
        pathSegments: buildPathSegments(fullPath),
        queryParameters: queryParams
    );

    headers = headers ?? {};
    if (contentType != null) {
      headers['Content-Type'] = contentType;
    }
    if (responseType != null) {
      headers['Accept'] = responseType;
    }
    //debugPrint('Putting $uri');
    final response = await put(uri, body: payload, headers: headers);

    if (!(response.statusCode == 200 || response.statusCode == 201)) {
      throw HttpException('Failed to put resource:  ${response.statusCode}');
    }

    return response.body;
  }

  /// Post Raw
  Future<String> postRaw(Object fullPath, Object payload,  String? contentType, String? responseType, Map<String, dynamic>? queryParams, Map<String, String>? headers) async {
    final uri = Uri(
        scheme: scheme,
        host: host,
        pathSegments: buildPathSegments(fullPath),
        queryParameters: queryParams
    );

    headers = headers ?? {};
    if (contentType != null) {
      headers['Content-Type'] = contentType;
    }
    if (responseType != null) {
      headers['Accept'] = responseType;
    }
    //debugPrint('Posting $uri');
    final response = await post(uri, body: payload, headers: headers);

    if (!(response.statusCode == 200 || response.statusCode == 201)) {
      throw HttpException('Failed to post resource: ${response.statusCode}');
    }

    return response.body;
  }

  /********** JSON Versions ****************************************************/

  /// Retrieves the given HUI envelope wrapped resource.  Pass in the full path to the resource endpoint.
  Future<ApiEnvelope> getJson(Object fullPath, Map<String, dynamic>? queryParams, Map<String, String>? headers) async {
    final rawBody = await getRaw(
        fullPath, 'application/json', queryParams, headers);
    return ApiEnvelope.fromJson(
        jsonDecode(rawBody) as Map<String, Object?>);
  }

  /// Retrieves the given HUI envelope wrapped resource.  Pass in the full path to the resource endpoint.
  Future<ApiEnvelope> putJson(Object fullPath, Map<String, dynamic> jsonPayload, Map<String, dynamic>? queryParams, Map<String, String>? headers) async {
    var payload = jsonEncode(jsonPayload);
    final rawBody = await putRaw(
        fullPath, payload, 'application/json; charset=UTF-8', 'application/json', queryParams, headers);
    return ApiEnvelope.fromJson(
        jsonDecode(rawBody) as Map<String, Object?>);
  }

  /// Retrieves the given HUI envelope wrapped resource.  Pass in the full path to the resource endpoint.
  Future<ApiEnvelope> postJson(Object fullPath, Map<String, dynamic> jsonHash, Map<String, dynamic>? queryParams, Map<String, String>? headers) async {
    var payload = jsonEncode(jsonHash);
    final rawBody = await postRaw(
        fullPath, payload, 'application/json; charset=UTF-8', 'application/json', queryParams, headers);
    return ApiEnvelope.fromJson(
        jsonDecode(rawBody) as Map<String, Object?>);
  }

  /********** Helper functions ************************************************/

  /// Converts the pathOrArray into an array of individual path segments,
  /// so that Uri can properly encode it.
  ///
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