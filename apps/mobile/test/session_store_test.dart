import 'dart:convert';

import 'package:dayflow/data/session_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where the sign-in is kept on the phone.
void main() {
  final saved = jsonEncode({
    'access_token': 'kept',
    'refresh_token': 'refresh',
    'expires_at': '2030-01-01T10:00:00.000',
    'user': {'id': 'u1'},
  });

  test('a login of the older version moves once', () async {
    SharedPreferences.setMockInitialValues({
      'session': saved,
      'code_verifier': 'secret',
    });
    FlutterSecureStorage.setMockInitialValues({});
    final store = SessionStore();
    await store.load();
    expect(store.value?.accessToken, 'kept');
    expect(await store.readCodeVerifier(), 'secret');

    final phone = await SharedPreferences.getInstance();
    expect(phone.containsKey('session'), isFalse);
    expect(phone.containsKey('code_verifier'), isFalse);

    // The next start reads it from the secure storage
    final restarted = SessionStore();
    await restarted.load();
    expect(restarted.value?.accessToken, 'kept');
  });

  test('a fresh install is signed out, whatever the phone kept', () async {
    SharedPreferences.setMockInitialValues({});
    final phone = {'session': saved};
    FlutterSecureStorage.setMockInitialValues(phone);
    final store = SessionStore();
    await store.load();
    expect(store.value, isNull);
    expect(phone, isEmpty);
  });

  test('a storage that does not work counts as signed out', () async {
    SharedPreferences.setMockInitialValues({'session': saved});
    // This map refuses every change
    FlutterSecureStorage.setMockInitialValues(const {});
    final store = SessionStore();
    await store.load();
    expect(store.value, isNull);
    // Signing in still works, until the app closes
    await store.save(
      Session.fromJson(jsonDecode(saved) as Map<String, dynamic>),
    );
    expect(store.value?.accessToken, 'kept');
  });

  test('a saved text that is not a login counts as signed out', () async {
    SharedPreferences.setMockInitialValues({'session': 'not json'});
    FlutterSecureStorage.setMockInitialValues({});
    final store = SessionStore();
    await store.load();
    expect(store.value, isNull);
  });
}
