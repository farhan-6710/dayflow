import 'package:dayflow/widgets/error_banner.dart';
import 'package:material_ui/material_ui.dart';

/// Why signing in failed, above the button, read aloud by a screen reader. Null
/// shows nothing.
class AuthError extends StatelessWidget {
  const AuthError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message == null) return const SizedBox.shrink();
    return Semantics(liveRegion: true, child: ErrorBanner(message: message));
  }
}
