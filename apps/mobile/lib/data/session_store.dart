import 'dart:convert';

import 'package:dayflow/services/api_answer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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

  /// The same login, now that the account has a password.
  Session withPassword() => Session(
    accessToken: accessToken,
    refreshToken: refreshToken,
    expiresAt: expiresAt,
    user: {...user, 'has_password': true},
  );

  Json toJson() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at': expiresAt.toIso8601String(),
    'user': user,
  };
}

/// Who is signed in, kept in the phone's secure storage. Null when nobody is.
class SessionStore extends ValueNotifier<Session?> {
  SessionStore() : super(null);

  static const _sessionKey = 'session';
  static const _codeKey = 'code_verifier';
  static const _isSetUpKey = 'secure_storage_ready';

  static const _secure = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  /// The saved sign-in, at app start. One that can't be read counts as none.
  Future<void> load() async {
    value = null;
    try {
      await _setUp();
      final saved = await _secure.read(key: _sessionKey);
      if (saved != null) value = Session.fromJson(jsonDecode(saved) as Json);
    } catch (e) {
      // Only the kind of error: its text can hold a part of the login
      debugPrint('The saved sign-in is not readable: ${e.runtimeType}');
    }
  }

  /// Once per install: moves the login of an older version here. Without one it
  /// empties the storage, which iOS keeps when the app is deleted. So a fresh
  /// install starts signed out.
  Future<void> _setUp() async {
    final phone = await SharedPreferences.getInstance();
    if (phone.getBool(_isSetUpKey) ?? false) return;
    for (final key in [_sessionKey, _codeKey]) {
      // Writing null deletes
      await _secure.write(key: key, value: phone.getString(key));
      await phone.remove(key);
    }
    await phone.setBool(_isSetUpKey, true);
  }

  Future<void> save(Session session) async {
    await _write(_sessionKey, jsonEncode(session.toJson()));
    value = session;
  }

  Future<void> clear() async {
    await _write(_sessionKey, null);
    value = null;
  }

  /// The secret that belongs to the last Google sign-in or email link. The
  /// link's code only works together with it.
  Future<void> saveCodeVerifier(String code) => _write(_codeKey, code);

  Future<String?> readCodeVerifier() => _secure.read(key: _codeKey);

  /// If the phone can't save, the sign-in lasts until the app closes.
  Future<void> _write(String key, String? text) async {
    try {
      await _secure.write(key: key, value: text);
    } catch (e) {
      debugPrint('Saving the sign-in failed: ${e.runtimeType}');
    }
  }
}
