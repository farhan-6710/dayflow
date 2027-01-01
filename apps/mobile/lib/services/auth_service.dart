import 'package:dayflow/constants/app_urls.dart';
import 'package:dayflow/data/session_store.dart';
import 'package:dayflow/services/api_answer.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

// Saving a session in `api.session` signs in, and clearing it signs out. The
// app follows it.

/// How the last Google sign-in or email link went, when there is something to
/// say. The app shows it in a toast.
final authLinkMessage = ValueNotifier<String?>(null);

/// Sign in with email and password.
Future<void> login(String email, String password) async {
  final body = {'email': email, 'password': password};
  final answer = await api.post('/auth/login', body);
  await api.session.save(Session.fromJson(answer));
}

/// Create an account. True when the email must be confirmed first.
Future<bool> signup(String name, String email, String password) async {
  final answer = await api.post('/auth/signup', {
    'full_name': name,
    'email': email,
    'password': password,
    'redirect_to': AppUrls.authCallback,
  });
  await api.session.saveCodeVerifier(answer['code_verifier'] as String);
  final session = answer['session'] as Json?;
  if (session != null) await api.session.save(Session.fromJson(session));
  return session == null;
}

/// Open Google's sign-in page in the browser. [finishAuthLink] gets the answer.
Future<void> startGoogleLogin() async {
  final body = {'redirect_to': AppUrls.authCallback};
  final answer = await api.post('/auth/google', body);
  await api.session.saveCodeVerifier(answer['code_verifier'] as String);
  final opened = await launchUrl(
    Uri.parse(answer['url'] as String),
    mode: LaunchMode.externalApplication,
  );
  if (!opened) throw const ApiException('Could not open the browser.');
}

/// Set a new password. An account that has one already needs [oldPassword].
Future<void> updatePassword(String password, {String? oldPassword}) async {
  final body = {'password': password, 'old_password': ?oldPassword};
  await api.put('/auth/password', body);
  // From now on the app asks for the old one
  final session = api.session.value;
  if (session != null) await api.session.save(session.withPassword());
}

/// Ask to change the email. It changes once the links in both inboxes are opened.
Future<void> updateEmail(String email) async {
  final body = {'email': email, 'redirect_to': AppUrls.authCallback};
  final answer = await api.put('/auth/email', body);
  await api.session.saveCodeVerifier(answer['code_verifier'] as String);
}

/// Sign out on this phone. It also works without a connection.
Future<void> logout() async {
  try {
    await api.post('/auth/logout');
  } on ApiException catch (e) {
    debugPrint('Signing out on the server failed: $e');
  }
  await api.session.clear();
}

/// Delete the account for good, then sign out on this phone. An account that
/// has a password needs [password].
Future<void> deleteAccount({String? password}) async {
  await api.delete('/auth/account', {'password': ?password});
  await api.session.clear();
}

/// A Google sign-in or email link came back to the app: trade its code for a
/// session.
Future<void> finishAuthLink(Uri link) async {
  if (link.scheme != 'dayflow' || link.host != 'auth') return;
  final params = link.queryParameters;
  final code = params['code'];
  if (code == null) {
    // A refused link says why. The first of the two links of an email change
    // only says to open the other one
    authLinkMessage.value = params['error_description'] ?? params['message'];
    return;
  }
  try {
    final codeVerifier = await api.session.readCodeVerifier();
    final body = {'code': code, 'code_verifier': codeVerifier};
    final answer = await api.post('/auth/exchange', body);
    await api.session.save(Session.fromJson(answer));
  } catch (e) {
    authLinkMessage.value = errorMessage(e);
  }
}
