import 'dart:convert';

import 'package:dayflow/data/session_store.dart';
import 'package:dayflow/services/api_answer.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

/// The login token: sent, renewed in time, kept on the phone and dropped.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  Json answer(String token, {int expiresIn = 3600}) => {
    'access_token': token,
    'refresh_token': 'refresh-$token',
    'expires_in': expiresIn,
    'user': {
      'id': 'u1',
      'email': 'me@test.dev',
      'full_name': 'Me',
      'created_at': '2026-03-01T10:00:00Z',
    },
  };

  /// An API whose requests land in [log], as "METHOD /path token".
  ApiClient apiWith(
    List<String> log,
    http.Response Function(http.Request request) respond,
  ) => ApiClient()
    ..client = MockClient((request) async {
      final token = request.headers['Authorization'];
      log.add('${request.method} ${request.url.path} $token');
      return respond(request);
    });

  http.Response json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);

  test('an old token is renewed once for requests at the same time', () async {
    final log = <String>[];
    final api = apiWith(
      log,
      (request) => json(
        request.url.path == '/auth/refresh' ? answer('new') : const <Json>[],
      ),
    );
    await api.session.save(Session.fromJson(answer('old', expiresIn: 30)));
    await Future.wait([api.getList('/tasks'), api.getList('/todos')]);
    expect(log, [
      'POST /auth/refresh null',
      'GET /tasks Bearer new',
      'GET /todos Bearer new',
    ]);
  });

  test('a refused renewal signs out', () async {
    final api = apiWith([], (_) => json({'error': 'Sign in.'}, 401));
    await api.session.save(Session.fromJson(answer('old', expiresIn: 30)));
    await expectLater(api.getList('/tasks'), throwsA(isA<ApiException>()));
    expect(api.session.value, isNull);
  });

  test('no connection keeps the sign-in and says what is wrong', () async {
    final api = apiWith([], (_) => throw http.ClientException('offline'));
    await api.session.save(Session.fromJson(answer('old', expiresIn: 30)));
    await expectLater(
      api.getList('/tasks'),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          startsWith("Couldn't reach the server"),
        ),
      ),
    );
    expect(api.session.value, isNotNull);
  });

  test('a late refusal of an old login keeps the new one', () async {
    late final ApiClient api;
    api = ApiClient()
      ..client = MockClient((_) async {
        // Someone signs in again before the answer arrives
        await api.session.save(Session.fromJson(answer('new')));
        return json({'error': 'Your session has ended.'}, 401);
      });
    await api.session.save(Session.fromJson(answer('old')));
    await expectLater(api.getList('/tasks'), throwsA(isA<ApiException>()));
    expect(api.session.value?.accessToken, 'new');
  });

  test('the sign-in is still there after a restart', () async {
    final first = ApiClient();
    await first.session.load();
    await first.session.save(Session.fromJson(answer('kept')));
    final restarted = ApiClient();
    await restarted.session.load();
    expect(restarted.session.value?.accessToken, 'kept');
    expect(restarted.session.value?.userId, 'u1');
  });
}
