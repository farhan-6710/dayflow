import 'package:dayflow/constants/brand_manifest.dart';

/// Where the app's requests and links go. Both come from
/// `--dart-define-from-file=env.json` (see `env.example.json`).
abstract final class AppUrls {
  /// The Express API (`apps/web/server`).
  static const api = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:4000',
  );

  /// The web app, for pages that open in the browser.
  static const web = String.fromEnvironment(
    'WEB_URL',
    defaultValue: BrandManifest.siteUrl,
  );

  /// A meeting's video call.
  static String meeting(String id) => '$web/meet/$id';

  /// Where Google and email links send the browser: the live site's desktop
  /// bridge page, already on the Supabase allow list. It forwards the `code`
  /// to `dayflow://auth/callback`, which opens the app.
  static const authCallback =
      '${BrandManifest.siteUrl}/auth/desktop-oauth-bridge';

  /// The web's forgot-password form. The reset finishes there, in one browser.
  static String forgotPassword({required bool isClient}) =>
      '${BrandManifest.siteUrl}/${isClient ? 'client-portal' : 'workspace'}'
      '/auth?form-type=forgot-password';
}
