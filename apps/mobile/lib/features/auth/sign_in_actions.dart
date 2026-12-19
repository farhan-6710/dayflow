import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/features/auth/google_mark.dart';
import 'package:dayflow/widgets/busy_label.dart';

/// Sign in, Google and demo buttons, then the create-account link.
/// While [isBusy] (a sign-in is running) the buttons are off.
class SignInActions extends StatelessWidget {
  const SignInActions({
    super.key,
    required this.isBusy,
    required this.onSignIn,
    required this.onGoogle,
    required this.onDemo,
    required this.onCreateAccount,
  });

  final bool isBusy;

  /// Checks the typed email and password.
  final VoidCallback onSignIn;
  final VoidCallback onGoogle;

  /// Signs in to the shared public demo account.
  final VoidCallback onDemo;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    const size = Size(double.infinity, AppSizes.tapTarget);
    return Column(
      spacing: AppSpace.md,
      children: [
        FilledButton(
          onPressed: isBusy ? null : onSignIn,
          style: FilledButton.styleFrom(minimumSize: size),
          child: BusyLabel('Sign in', isBusy: isBusy),
        ),
        Row(
          spacing: AppSpace.md,
          children: [
            const Expanded(child: Divider()),
            Text(
              'or',
              style: AppTextStyles.bodySmall.copyWith(
                color: palette.mutedForeground,
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        OutlinedButton.icon(
          onPressed: isBusy ? null : onGoogle,
          style: OutlinedButton.styleFrom(
            minimumSize: size,
            foregroundColor: palette.foreground,
            backgroundColor: palette.card,
            side: BorderSide(color: palette.border),
          ),
          icon: const GoogleMark(),
          label: const Text('Continue with Google'),
        ),
        FilledButton.icon(
          onPressed: isBusy ? null : onDemo,
          style: FilledButton.styleFrom(
            minimumSize: size,
            backgroundColor: palette.success,
            foregroundColor: palette.successForeground,
          ),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward_rounded, size: 20),
          label: const Text('Continue with demo account'),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              'New here?',
              style: AppTextStyles.label.copyWith(
                color: palette.mutedForeground,
              ),
            ),
            TextButton(
              onPressed: isBusy ? null : onCreateAccount,
              style: TextButton.styleFrom(foregroundColor: palette.foreground),
              child: Text(
                'Create an account',
                style: AppTextStyles.label.copyWith(
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
