import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// A problem worth showing the user: no internet, a bad key, and so on.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Sends a GET request and gives back the decoded JSON.
/// Every API class uses it, so the error messages read the same everywhere.
Future<Object?> getJson(
  http.Client client,
  Uri uri, {
  required String api,
  Map<String, String> headers = const {},
}) async {
  final http.Response response;
  try {
    response = await client
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 10));
  } on TimeoutException {
    throw ApiException('$api took too long to answer. Try again.');
  } on http.ClientException {
    throw const ApiException(
      'No connection. Check your internet and try again.',
    );
  }
  return decodeOrThrow(response, api);
}

/// Turns an HTTP answer into JSON, or into a message the user can act on.
Object? decodeOrThrow(http.Response response, String api) {
  final code = response.statusCode;
  switch (code) {
    case 200:
      return jsonDecode(response.body);
    case 401 || 403:
      throw ApiException(
        '$api refused the request ($code). Check the key or token.',
      );
    case 404:
      throw ApiException('$api could not find that ($code). Check the id.');
    case >= 500:
      throw ApiException('$api is having problems ($code). Try again later.');
    default:
      throw ApiException('$api answered $code.');
  }
}
