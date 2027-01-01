import 'package:dayflow/features/auth/google_icon.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Sign in with Google, or open the shared demo account without one. Null turns
/// a button off.
class OtherSignInOptions extends StatelessWidget {
  const OtherSignInOptions({
    super.key,
    required this.onGoogle,
    required this.onDemo,
  });

  final VoidCallback? onGoogle;
  final VoidCallback? onDemo;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final quiet = AppTextStyles.bodySmall.copyWith(
      color: palette.mutedForeground,
    );
    const size = Size.fromHeight(AppSizes.tapTarget);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.lg),
          child: Row(
            spacing: AppSpace.md,
            children: [
              const Expanded(child: Divider()),
              Text('or', style: quiet),
              const Expanded(child: Divider()),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: onGoogle,
          style: OutlinedButton.styleFrom(minimumSize: size),
          icon: const GoogleIcon(),
          label: const Text('Continue with Google'),
        ),
        const SizedBox(height: AppSpace.md),
        FilledButton.icon(
          onPressed: onDemo,
          style: FilledButton.styleFrom(
            minimumSize: size,
            backgroundColor: palette.success,
            foregroundColor: palette.onBrand,
          ),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward_rounded, size: 20),
          label: const Text('Continue with demo account'),
        ),
        const SizedBox(height: AppSpace.sm),
        Text(
          'No account needed. It opens a shared account with sample data.',
          textAlign: TextAlign.center,
          style: quiet,
        ),
        const SizedBox(height: AppSpace.md),
      ],
    );
  }
}
