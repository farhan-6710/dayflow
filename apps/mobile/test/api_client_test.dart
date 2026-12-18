import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/services/session_store.dart';

/// The login token: sent, renewed in time, kept on the phone and dropped.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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
  ) => ApiClient(
    client: MockClient((request) async {
      final token = request.headers['Authorization'];
      log.add('${request.method} ${request.url.path} $token');
      return respond(request);
    }),
  );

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
    await Future.wait([api.rows('/tasks'), api.rows('/todos')]);
    expect(log, [
      'POST /auth/refresh null',
      'GET /tasks Bearer new',
      'GET /todos Bearer new',
    ]);
  });

  test('a refused renewal signs out', () async {
    final api = apiWith([], (_) => json({'error': 'Sign in.'}, 401));
    await api.session.save(Session.fromJson(answer('old', expiresIn: 30)));
    await expectLater(api.rows('/tasks'), throwsA(isA<ApiException>()));
    expect(api.session.value, isNull);
  });

  test('no connection keeps the sign-in and says what is wrong', () async {
    final api = apiWith([], (_) => throw http.ClientException('offline'));
    await api.session.save(Session.fromJson(answer('old', expiresIn: 30)));
    await expectLater(
      api.rows('/tasks'),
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

  test('the sign-in is still there after a restart', () async {
    await ApiClient().session.save(Session.fromJson(answer('kept')));
    final restarted = AuthService(ApiClient(), links: const Stream.empty());
    expect((await restarted.changes.first)?.email, 'me@test.dev');
  });

  test('a link back from Google signs in with its code', () async {
    final log = <String>[];
    final api = apiWith(log, (_) => json(answer('google')));
    await api.session.saveCodeVerifier('secret');
    AuthService(
      api,
      links: Stream.value(Uri.parse('dayflow://auth/callback?code=abc')),
    );
    await pumpEventQueue();
    expect(log, ['POST /auth/exchange null']);
    expect(api.session.value?.accessToken, 'google');
  });

  test('a refused link says why', () async {
    final auth = AuthService(
      apiWith([], (_) => json(const {})),
      links: Stream.value(
        Uri.parse('dayflow://auth/callback?error_description=Link+expired'),
      ),
    );
    await pumpEventQueue();
    expect(auth.linkProblem.value, 'Link expired');
  });
}
