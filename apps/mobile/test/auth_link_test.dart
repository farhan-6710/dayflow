import 'dart:convert';

import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('a link back to the app', () {
    final requests = <String>[];

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      requests.clear();
      authLinkMessage.value = null;
      await api.session.load();
      api.client = MockClient((request) async {
        requests.add('${request.method} ${request.url.path} ${request.body}');
        return http.Response(
          jsonEncode({
            'access_token': 'google',
            'refresh_token': 'refresh',
            'expires_in': 3600,
            'user': {'id': 'u1'},
          }),
          200,
        );
      });
    });

    test('signs in with its code', () async {
      await api.session.saveCodeVerifier('secret');
      await finishAuthLink(Uri.parse('dayflow://auth/callback?code=abc'));
      expect(requests, [
        'POST /auth/exchange {"code":"abc","code_verifier":"secret"}',
      ]);
      expect(api.session.value?.accessToken, 'google');
    });

    test('says why it was refused', () async {
      await finishAuthLink(
        Uri.parse('dayflow://auth/callback?error_description=Link+expired'),
      );
      expect(authLinkMessage.value, 'Link expired');
      expect(requests, isEmpty);
    });

    test(
      'without a code, from an email change, only shows its message',
      () async {
        await finishAuthLink(
          Uri.parse('dayflow://auth/callback?message=Open+the+other+link'),
        );
        expect(authLinkMessage.value, 'Open the other link');
        expect(requests, isEmpty);
      },
    );
  });
}
