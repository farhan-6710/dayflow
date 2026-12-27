import 'dart:convert';

import 'package:dayflow/constants/app_urls.dart';
import 'package:dayflow/data/session_store.dart';
import 'package:dayflow/services/api_answer.dart';
import 'package:dayflow/services/local_zone.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

export 'package:dayflow/services/api_answer.dart';

/// The one API client, used by every service.
final api = ApiClient();

/// Every request to the Express API, like `lib/axios.js` on web. It adds and
/// renews the login token, and turns a failure into an [ApiException].
class ApiClient {
  static const _timeout = Duration(seconds: 20);

  /// Tests replace it with one that answers without a network.
  http.Client client = http.Client();
  final session = SessionStore();

  /// The renewal running now, so requests at the same moment share it.
  Future<void>? _renewing;

  Future<List<Json>> getList(String path, {Map<String, String>? query}) async {
    final rows = await _send('GET', path, query: query) as List<dynamic>;
    return rows.cast<Json>();
  }

  Future<Json> get(String path, {Map<String, String>? query}) async =>
      await _send('GET', path, query: query) as Json;

  Future<Json> post(String path, [Json? body]) async =>
      await _send('POST', path, body: body) as Json;

  Future<Json> put(String path, Json body) async =>
      await _send('PUT', path, body: body) as Json;

  Future<Json> patch(String path, Json body) async =>
      await _send('PATCH', path, body: body) as Json;

  Future<Json> delete(String path) async => await _send('DELETE', path) as Json;

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
  }) async {
    final token = await freshToken();
    final answer = await _request(
      method,
      path,
      token: token,
      query: query,
      body: body,
    );
    // This login is over. A late answer to an older one must not end a newer one
    if (answer.statusCode == 401 &&
        token != null &&
        token == session.value?.accessToken) {
      await session.clear();
    }
    return readAnswer(answer);
  }

  /// The login token, renewed first when it is old. Null when signed out.
  Future<String?> freshToken() async {
    final current = session.value;
    if (current != null && current.isOld) {
      _renewing ??= _renew(current).whenComplete(() => _renewing = null);
      await _renewing;
    }
    return session.value?.accessToken;
  }

  Future<void> _renew(Session old) async {
    final body = {'refresh_token': old.refreshToken};
    final answer = await _request('POST', '/auth/refresh', body: body);
    // Refused: this login is over. Any other failure keeps it
    if (answer.statusCode == 400 || answer.statusCode == 401) {
      return session.clear();
    }
    await session.save(Session.fromJson(readAnswer(answer)! as Json));
  }

  Future<http.Response> _request(
    String method,
    String path, {
    String? token,
    Map<String, String>? query,
    Json? body,
  }) async {
    final address = Uri.parse('${AppUrls.api}$path');
    final request = http.Request(
      method,
      address.replace(queryParameters: query),
    );
    request.headers['Content-Type'] = 'application/json';
    // Tells the server when the user's day starts
    request.headers['Timezone'] = await LocalZone.getName();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);
    try {
      final answer = await client.send(request).timeout(_timeout);
      return await http.Response.fromStream(answer).timeout(_timeout);
    } catch (e) {
      debugPrint('$method $path: $e');
      throw const ApiException(
        "Couldn't reach the server. Check your connection and try again.",
      );
    }
  }
}
