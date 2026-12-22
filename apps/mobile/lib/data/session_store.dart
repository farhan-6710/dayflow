import 'dart:convert';

import 'package:dayflow/services/api_answer.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The login tokens and the signed-in user, as `/auth/login` answers them.
class Session {
  const Session({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.user,
  });

  /// From the API (`expires_in`) or from this phone (`expires_at`). The time
  /// follows the phone's own clock, so a wrong clock does no harm.
  factory Session.fromJson(Json json) => Session(
    accessToken: json['access_token'] as String,
    refreshToken: json['refresh_token'] as String,
    expiresAt: json['expires_at'] is String
        ? DateTime.parse(json['expires_at'] as String)
        : DateTime.now().add(Duration(seconds: json['expires_in'] as int)),
    user: json['user'] as Json,
  );

  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;
  final Json user;

  String get userId => user['id'] as String;

  /// About to run out, so it needs a new token first.
  bool get isOld =>
      expiresAt.isBefore(DateTime.now().add(const Duration(minutes: 1)));

  Json toJson() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at': expiresAt.toIso8601String(),
    'user': user,
  };
}

/// Who is signed in, kept on this phone. Null when nobody is.
class SessionStore extends ValueNotifier<Session?> {
  SessionStore() : super(null);

  static const _sessionKey = 'session';
  static const _codeKey = 'code_verifier';

  Future<SharedPreferences> get _phone => SharedPreferences.getInstance();

  /// The saved sign-in, at app start. One that can't be read counts as none.
  Future<void> load() async {
    final phone = await _phone;
    final saved = phone.getString(_sessionKey);
    if (saved == null) {
      value = null;
      return;
    }
    try {
      value = Session.fromJson(jsonDecode(saved) as Json);
    } catch (e) {
      debugPrint('The saved sign-in is not readable: $e');
      await clear();
    }
  }

  Future<void> save(Session session) async {
    final phone = await _phone;
    await phone.setString(_sessionKey, jsonEncode(session.toJson()));
    value = session;
  }

  Future<void> clear() async {
    final phone = await _phone;
    await phone.remove(_sessionKey);
    value = null;
  }

  /// The secret that belongs to the last Google sign-in or email link. The
  /// link's code only works together with it.
  Future<void> saveCodeVerifier(String code) async {
    final phone = await _phone;
    await phone.setString(_codeKey, code);
  }

  Future<String?> readCodeVerifier() async {
    final phone = await _phone;
    return phone.getString(_codeKey);
  }
}
