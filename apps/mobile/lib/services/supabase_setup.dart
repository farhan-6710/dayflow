import 'package:supabase_flutter/supabase_flutter.dart';

/// Connects to the same Supabase project as web. The values come from
/// `--dart-define-from-file=env.json` (see `env.example.json`): only the
/// public URL and the publishable key, never a secret.
abstract final class SupabaseSetup {
  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /// Starts the client: PKCE sign-in, a saved session and auto refresh.
  static Future<void> init() async {
    if (_url.isEmpty || _key.isEmpty) {
      throw StateError(
        'Missing SUPABASE_URL or SUPABASE_PUBLISHABLE_KEY. '
        'Run with --dart-define-from-file=env.json (see env.example.json).',
      );
    }
    await Supabase.initialize(url: _url, publishableKey: _key);
  }
}
