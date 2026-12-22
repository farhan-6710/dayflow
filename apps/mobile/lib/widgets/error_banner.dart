import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// Says what went wrong in a red box, with "Try again" when [onRetry] is given.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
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
          if (onRetry != null)
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
