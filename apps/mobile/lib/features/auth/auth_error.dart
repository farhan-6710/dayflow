import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// Why signing in failed, above the button. Null shows nothing.
class AuthError extends StatelessWidget {
  const AuthError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message == null) return const SizedBox.shrink();
    final palette = context.palette;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpace.md),
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: palette.destructive.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(color: palette.destructive.withValues(alpha: 0.4)),
        ),
        child: Row(
          spacing: AppSpace.sm,
          children: [
            Icon(Icons.error_outline_rounded, color: palette.destructive),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.label.copyWith(color: palette.foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
