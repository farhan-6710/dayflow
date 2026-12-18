import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:dayflow/constants/app_urls.dart';
import 'package:dayflow/models/auth_account.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/session_store.dart';

/// Sign in, sign up and account changes (the API's `/auth`). Failures throw an [ApiException] whose message the screen can show.
class AuthService {
  /// Tests pass their own [links].
  AuthService(this._api, {Stream<Uri>? links}) {
    (links ?? AppLinks().uriLinkStream).listen(_finishLink);
    _api.session.addListener(() => _changes.add(_account));
  }

  final ApiClient _api;
  final _changes = StreamController<AuthAccount?>.broadcast();

  /// Why the last Google sign-in or email link did not work, or null.
  final linkProblem = ValueNotifier<String?>(null);

  /// A message to show for a failed call.
  static String messageFor(Object error) => error is ApiException
      ? error.message
      : 'Something went wrong. Check your connection and try again.';

  /// The signed-in account, first the one saved on this phone, then every
  /// change to it (null after sign-out).
  Stream<AuthAccount?> get changes async* {
    await _api.session.load();
    yield _account;
    yield* _changes.stream;
  }

  AuthAccount? get _account {
    final user = _api.session.value?.user;
    return user == null ? null : AuthAccount.fromUser(user);
  }

  Future<void> signInWithEmail(String email, String password) async {
    final body = {'email': email.trim(), 'password': password};
    final answer = await _api.row('POST', '/auth/login', body: body);
    await _api.session.save(Session.fromJson(answer));
  }

  /// Opens Google in the browser. [_finishLink] gets the answer.
  Future<void> signInWithGoogle() async {
    final body = {'redirect_to': AppUrls.authCallback};
    final answer = await _api.row('POST', '/auth/google', body: body);
    await _api.session.saveCodeVerifier(answer['code_verifier'] as String);
    final opened = await launchUrl(
      Uri.parse(answer['url'] as String),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) throw const ApiException('Could not open the browser.');
  }

  /// Creates an account. Returns true when the email must be confirmed first.
  Future<bool> signUp(String name, String email, String password) async {
    final answer = await _api.row(
      'POST',
      '/auth/signup',
      body: {
        'full_name': name.trim(),
        'email': email.trim(),
        'password': password,
        'redirect_to': AppUrls.authCallback,
      },
    );
    await _api.session.saveCodeVerifier(answer['code_verifier'] as String);
    final session = answer['session'] as Json?;
    if (session != null) await _api.session.save(Session.fromJson(session));
    return session == null;
  }

  Future<void> updatePassword(String password) =>
      _api.row('PUT', '/auth/password', body: {'password': password});

  /// Confirmation links go to both inboxes; the email changes once they are
  /// opened.
  Future<void> updateEmail(String email) async {
    final body = {'email': email.trim(), 'redirect_to': AppUrls.authCallback};
    final answer = await _api.row('PUT', '/auth/email', body: body);
    await _api.session.saveCodeVerifier(answer['code_verifier'] as String);
  }

  /// This phone only, so it never ends other people's demo sessions.
  /// Without a connection the phone still forgets the login.
  Future<void> signOut() async {
    try {
      await _api.row('POST', '/auth/logout');
    } on ApiException catch (e) {
      debugPrint('Signing out on the server failed: $e');
    }
    await _api.session.clear();
  }

  /// A Google sign-in or email link came back to the app: trade its code for
  /// a session.
  Future<void> _finishLink(Uri link) async {
    if (link.scheme != 'dayflow' || link.host != 'auth') return;
    linkProblem.value = null;
    try {
      final problem = link.queryParameters['error_description'];
      if (problem != null) throw ApiException(problem);
      final body = {
        'code': link.queryParameters['code'],
        'code_verifier': await _api.session.readCodeVerifier(),
      };
      final answer = await _api.row('POST', '/auth/exchange', body: body);
      await _api.session.save(Session.fromJson(answer));
    } catch (e) {
      linkProblem.value = messageFor(e);
    }
  }
}
