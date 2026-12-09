import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:dayflow/constants/brand_manifest.dart';

/// Who is signed in, as the app needs it.
typedef AuthAccount = ({String email, String name});

/// Every Supabase Auth call, as on web (`services/authService.ts`).
/// Failures throw an [AuthException] whose message the screen can show.
class AuthService {
  /// Where Google and email links send the browser: the live site's desktop
  /// bridge page, already on the Supabase allow list. It forwards the `code`
  /// to `dayflow://auth/callback`, which opens the app, and supabase_flutter
  /// finishes the sign-in. Supabase won't redirect to `dayflow://` itself:
  /// a redirect it doesn't allow falls back to the Site URL.
  static final callbackUrl =
      '${BrandManifest.siteUrl}/auth/desktop-oauth-bridge';

  /// The web's forgot-password form. The reset finishes there, in one browser.
  static final forgotPasswordUrl =
      '${BrandManifest.siteUrl}/workspace/auth?form-type=forgot-password';

  /// A message to show for a failed auth call.
  static String messageFor(Object error) => error is AuthException
      ? error.message
      : 'Something went wrong. Check your connection and try again.';

  GoTrueClient get _auth => Supabase.instance.client.auth;

  /// The signed-in account, and every change to it (null after sign-out).
  /// It first replays the saved session, so it also covers app start.
  Stream<AuthAccount?> get changes =>
      _auth.onAuthStateChange.map((state) => _account(state.session?.user));

  static AuthAccount? _account(User? user) {
    if (user == null) return null;
    final email = user.email ?? '';
    final name = user.userMetadata?['full_name'];
    return (
      email: email,
      name: name is String && name.isNotEmpty ? name : email,
    );
  }

  Future<void> signInWithEmail(String email, String password) =>
      _auth.signInWithPassword(email: email.trim(), password: password);

  /// Opens Google in the browser. The session arrives through [callbackUrl].
  Future<void> signInWithGoogle() async {
    final opened = await _auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: callbackUrl,
      authScreenLaunchMode: LaunchMode.externalApplication,
      queryParams: const {'access_type': 'offline', 'prompt': 'consent'},
    );
    if (!opened) throw const AuthException('Could not open the browser.');
  }

  /// Creates an account. Returns true when Supabase wants the email
  /// confirmed first (no session yet), as on web.
  Future<bool> signUp(String name, String email, String password) async {
    final result = await _auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': name.trim()},
      emailRedirectTo: callbackUrl,
    );
    return result.session == null;
  }

  Future<void> updatePassword(String password) => _auth.updateUser(
    UserAttributes(password: password, data: {'password_set': true}),
  );

  /// Supabase emails confirmation links; the email changes once confirmed.
  Future<void> updateEmail(String email) => _auth.updateUser(
    UserAttributes(email: email.trim().toLowerCase()),
    emailRedirectTo: callbackUrl,
  );

  /// This phone only. A global sign-out would end every visitor's session
  /// on the shared demo account.
  Future<void> signOut() => _auth.signOut(scope: SignOutScope.local);
}
