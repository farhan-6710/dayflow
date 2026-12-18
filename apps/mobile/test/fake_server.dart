import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:dayflow/constants/demo_account.dart';
import 'package:dayflow/services/session_store.dart';

import 'fake_tables.dart';

/// The Express API in memory: login, profile, and which path gets which rows. It answers as the real
/// one does, so tests run the app's own services.
class FakeServer {
  late final client = MockClient(_answer);

  final _tables = FakeTables();
  final profile = <String, dynamic>{
    'display_name': 'Demo User',
    'avatar_url': 'https://example.com/me.png',
  };
  final settings = <String, dynamic>{
    'page_transitions': true,
    'in_app_reminders': true,
    'email_updates': false,
    'desktop_alerts': true,
    'weekly_digest': false,
  };

  String password = DemoAccount.password;

  /// Whether the demo account is the client Eat Rite in the portal.
  bool isClient = true;

  /// Requests starting with this "METHOD /path" fail.
  String? failing;

  /// Each request as "METHOD /path".
  final requests = <String>[];

  Future<http.Response> _answer(http.Request request) async {
    final path = request.url.path;
    final name = '${request.method} $path';
    requests.add(name);
    final body = request.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Json;
    if (failing != null && name.startsWith(failing!)) {
      return jsonAnswer({'error': 'The server said no.'}, 500);
    }
    if (path.startsWith('/auth/')) return _auth(name, body);
    if (request.headers['Authorization'] != 'Bearer token') {
      return jsonAnswer({'error': 'Sign in to continue.'}, 401);
    }
    return switch (name) {
      'GET /profile' => jsonAnswer(profile),
      'PUT /profile' => jsonAnswer(profile..addAll(body)),
      'GET /profile/settings' => jsonAnswer(settings),
      'PUT /profile/settings' => jsonAnswer(settings..addAll(body)),
      'POST /portal/link' => jsonAnswer({'is_client': isClient}),
      'GET /portal/projects' => jsonAnswer([
        for (final project in _tables.sharedProjects)
          {...project, 'provider_name': 'Farhan'},
      ]),
      'GET /portal/activities' => jsonAnswer(
        _tables.activities({
          for (final project in _tables.sharedProjects) project['id'],
        }),
      ),
      'GET /activities' => jsonAnswer(
        _tables.activities(_tables.scope(request.url)),
      ),
      'GET /activities/open-count' => jsonAnswer({
        'tasks': _tables.openCount('/activities/tasks'),
        'meetings': _tables.openCount('/activities/meetings'),
      }),
      _ when path.startsWith('/activities/messages/') => _tables.message(
        request.method,
        path.split('/')[3],
        body,
      ),
      _ => _tables.answer(
        request.method,
        path,
        request.url.queryParameters,
        body,
      ),
    };
  }

  http.Response _auth(String name, Json body) {
    switch (name) {
      case 'POST /auth/login' || 'POST /auth/refresh':
        final isRight =
            body['email'] == DemoAccount.email && body['password'] == password;
        if (!isRight && !body.containsKey('refresh_token')) {
          return jsonAnswer({'error': 'Invalid login credentials'}, 400);
        }
        return jsonAnswer({
          'access_token': 'token',
          'refresh_token': 'refresh',
          'expires_in': 3600,
          'user': {
            'id': 'u1',
            'email': DemoAccount.email,
            'full_name': 'Demo User',
            'created_at': '2026-03-01T10:00:00Z',
          },
        });
      case 'PUT /auth/password':
        password = body['password'] as String;
    }
    return jsonAnswer({'success': true});
  }
}
