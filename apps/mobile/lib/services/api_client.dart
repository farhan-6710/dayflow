import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'package:dayflow/constants/app_urls.dart';
import 'package:dayflow/services/session_store.dart';

export 'package:dayflow/services/session_store.dart' show Json;

/// A request that failed, with a message the screen can show.
class ApiException implements Exception {
  const ApiException(this.message, [this.status]);

  final String message;
  final int? status;

  @override
  String toString() => message;
}

/// Every request to the Express API, as on web (`lib/axios.js`): it adds the
/// login token, renews it before it runs out, and turns a failure into an
/// [ApiException] with the server's own message.
class ApiClient {
  /// Tests pass a [client] that answers without a network.
  ApiClient({http.Client? client}) : _http = client ?? http.Client();

  static const _timeout = Duration(seconds: 20);

  final http.Client _http;
  final session = SessionStore();

  /// The renewal running now, so requests at the same moment share it.
  Future<void>? _renewing;

  Future<List<Json>> rows(String path, {Map<String, String>? query}) async =>
      (await send('GET', path, query: query) as List<dynamic>).cast<Json>();

  Future<Json> row(String method, String path, {Json? body}) async =>
      await send(method, path, body: body) as Json;

  Future<Object?> send(
    String method,
    String path, {
    Map<String, String>? query,
    Json? body,
  }) async {
    final token = await freshToken();
    final answer = await _request(method, path, token, query, body);
    // The server no longer accepts this login.
    if (answer.statusCode == 401 && token != null) await session.clear();
    return _read(answer);
  }

  /// The login token, renewed first when it is about to run out. Null when
  /// nobody is signed in.
  Future<String?> freshToken() async {
    final current = session.value;
    if (current != null && current.isOld) {
      await (_renewing ??= _renew(current)
          .whenComplete(() => _renewing = null));
    }
    return session.value?.accessToken;
  }

  Future<void> _renew(Session old) async {
    final body = {'refresh_token': old.refreshToken};
    final answer = await _request('POST', '/auth/refresh', null, null, body);
    // Refused: this login is over. Any other failure keeps it.
    if (answer.statusCode == 400 || answer.statusCode == 401) {
      return session.clear();
    }
    await session.save(Session.fromJson(_read(answer)! as Json));
  }

  Future<http.Response> _request(
    String method,
    String path,
    String? token,
    Map<String, String>? query,
    Json? body,
  ) async {
    final address = Uri.parse('${AppUrls.api}$path');
    final request = http.Request(
      method,
      address.replace(queryParameters: query),
    )..headers['Content-Type'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);
    try {
      final answer = await _http.send(request).timeout(_timeout);
      return await http.Response.fromStream(answer).timeout(_timeout);
    } catch (e) {
      debugPrint('$method $path: $e');
      throw const ApiException(
        "Couldn't reach the server. Check your connection and try again.",
      );
    }
  }

  static Object? _read(http.Response answer) {
    Object? data;
    try {
      data = jsonDecode(utf8.decode(answer.bodyBytes));
    } on FormatException {
      // Not from our server, such as a page of a Wi-Fi sign-in.
      throw ApiException(
        'The server did not answer. Try again.',
        answer.statusCode,
      );
    }
    if (answer.statusCode < 400) return data;
    final message = data is Json ? data['error'] : null;
    throw ApiException(
      message is String ? message : 'Something went wrong. Please try again.',
      answer.statusCode,
    );
  }
}
