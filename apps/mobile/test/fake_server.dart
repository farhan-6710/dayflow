import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:dayflow/constants/demo_account.dart';
import 'package:dayflow/services/api_client.dart';

import 'fake_assistant.dart';
import 'fake_reads.dart';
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

  /// Whether a freelancer gave this user portal access.
  bool isClient = false;

  /// The server refuses every login from now on.
  bool hasEndedSession = false;

  /// How long each answer takes, to see what shows while saving.
  Duration delay = Duration.zero;

  /// Requests starting with this "METHOD /path" fail.
  String? failing;

  /// Each request as "METHOD /path", with its body.
  final requests = <String>[];

  /// Like someone who just signed up: no rows anywhere.
  void clear() => _tables.clear();

  /// A task that was there before the app opened.
  void addTask(Json task) => _tables.answer('POST', '/tasks', const {}, task);

  Future<http.Response> _answer(http.Request request) async {
    final path = request.url.path;
    final name = '${request.method} $path';
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    requests.add('$name ${request.body}'.trim());
    final body = request.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Json;
    if (failing != null && name.startsWith(failing!)) {
      return jsonAnswer({'error': 'The server said no.'}, 500);
    }
    if (path.startsWith('/auth/')) return _auth(name, body);
    if (hasEndedSession || request.headers['Authorization'] != 'Bearer token') {
      return jsonAnswer({'error': 'Sign in to continue.'}, 401);
    }
    return switch (name) {
      'GET /profile' => jsonAnswer(profile),
      'PUT /profile' => jsonAnswer(profile..addAll(body)),
      'GET /profile/settings' => jsonAnswer(settings),
      'PUT /profile/settings' => jsonAnswer(settings..addAll(body)),
      'POST /assistant' => fakeAssistant(body),
      'POST /portal/link' => jsonAnswer({'is_client': isClient}),
      'GET /portal/projects' => jsonAnswer(_tables.portalProjects()),
      'GET /portal/activities' => jsonAnswer(_tables.activities('p2')),
      'GET /portal/tasks' => jsonAnswer(_tables.portalTasks()),
      'GET /activities' => jsonAnswer(
        _tables.activities(request.url.queryParameters['project_id']),
      ),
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
