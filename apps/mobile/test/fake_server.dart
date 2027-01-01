import 'dart:convert';

import 'package:dayflow/constants/demo_account.dart';
import 'package:dayflow/services/api_answer.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;

import 'fake_assistant.dart';
import 'fake_reads.dart';
import 'fake_tables.dart';

/// The Express API in memory: login, profile, and which path gets which rows. It answers as the real
/// one does, so tests run the app's own services.
class FakeServer {
  late final client = MockClient(_answer);

  static const _demoCannotChange = {
    'PUT /auth/password',
    'PUT /auth/email',
    'PUT /profile',
    'DELETE /auth/account',
  };

  final _tables = FakeTables();
  final profile = <String, dynamic>{
    'display_name': 'Demo User',
    'avatar_url': 'https://example.com/me.png',
  };
  final settings = <String, dynamic>{'page_transitions': true};

  /// The one account. The server refuses changes to the demo account.
  String email = DemoAccount.email;
  String password = DemoAccount.password;

  /// False for someone who has only signed in with Google.
  bool hasPassword = true;

  /// The Gemini API key of the user. Null means none.
  String? assistantKey;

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

  /// Each request as "METHOD /path?filters".
  final addresses = <String>[];

  /// Like someone who just signed up: no rows anywhere.
  void clear() => _tables.clear();

  /// A task that was there before the app opened.
  void addTask(Json task) => _tables.answer('POST', '/tasks', const {}, task);

  Future<http.Response> _answer(http.Request request) async {
    final path = request.url.path;
    final name = '${request.method} $path';
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    addresses.add('${request.method} ${request.url.path}?${request.url.query}');
    requests.add('$name ${request.body}'.trim());
    final body = request.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Json;
    if (failing != null && name.startsWith(failing!)) {
      return jsonAnswer({'error': 'The server said no.'}, 500);
    }
    if (email == DemoAccount.email && _demoCannotChange.contains(name)) {
      return jsonAnswer({'error': "The demo account can't be changed."}, 403);
    }
    if (path.startsWith('/auth/')) return _auth(name, body);
    if (hasEndedSession || request.headers['Authorization'] != 'Bearer token') {
      return jsonAnswer({'error': 'Sign in to continue.'}, 401);
    }
    final filters = request.url.queryParameters;
    final read = _tables.read(name, filters);
    if (read != null) return jsonAnswer(read);
    return switch (name) {
      'GET /profile' => jsonAnswer(profile),
      'PUT /profile' => jsonAnswer(profile..addAll(body)),
      'GET /profile/settings' => jsonAnswer(settings),
      'PUT /profile/settings' => jsonAnswer(settings..addAll(body)),
      _ when path == '/profile/assistant-key' => _assistantKey(
        request.method,
        body,
      ),
      'POST /assistant' => fakeAssistant(body),
      'POST /portal-access' => jsonAnswer({'has_portal_access': isClient}),
      _ when path.startsWith('/activities/messages/') => _tables.message(
        request.method,
        path.split('/')[3],
        body,
      ),
      _ => _tables.answer(request.method, path, filters, body),
    };
  }

  http.Response _assistantKey(String method, Json body) {
    if (method == 'GET') {
      final key = assistantKey;
      return jsonAnswer({
        'is_saved': key != null,
        'last_four': key?.substring(key.length - 4),
      });
    }
    final key = body['assistant_key'] as String?;
    if (method == 'PUT' && key!.length < 20) {
      return jsonAnswer({
        'error': 'This is not a Gemini API key. Paste the whole key from Google AI Studio.',
      }, 400);
    }
    assistantKey = key;
    return jsonAnswer({'success': true});
  }

  http.Response _auth(String name, Json body) {
    switch (name) {
      case 'POST /auth/login' || 'POST /auth/refresh':
        final isRight = body['email'] == email && body['password'] == password;
        if (!isRight && !body.containsKey('refresh_token')) {
          return jsonAnswer({'error': 'Invalid login credentials'}, 400);
        }
        return jsonAnswer({
          'access_token': 'token',
          'refresh_token': 'refresh',
          'expires_in': 3600,
          'user': {
            'id': 'u1',
            'email': email,
            'full_name': 'Demo User',
            'has_password': hasPassword,
            'created_at': '2026-03-01T10:00:00Z',
          },
        });
      case 'PUT /auth/password':
        if (hasPassword && body['old_password'] != password) {
          return jsonAnswer({'error': 'The old password is not correct.'}, 400);
        }
        password = body['password'] as String;
        hasPassword = true;
      case 'DELETE /auth/account':
        if (hasPassword && body['password'] != password) {
          return jsonAnswer({'error': 'The password is not correct.'}, 400);
        }
    }
    return jsonAnswer({'success': true});
  }
}
