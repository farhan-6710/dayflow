import 'package:dayflow/features/auth/auth_switch_link.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// After creating an account: the link in the email finishes it, and opens the
/// app signed in.
class CheckInbox extends StatelessWidget {
  const CheckInbox({
    super.key,
    required this.email,
    required this.onChangeEmail,
    required this.onSignIn,
  });

  final String email;
  final VoidCallback onChangeEmail;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final quiet = AppTextStyles.body.copyWith(color: palette.mutedForeground);
    return Semantics(
      liveRegion: true,
      child: Column(
        spacing: AppSpace.md,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: palette.card,
              shape: BoxShape.circle,
              border: Border.all(color: palette.border),
            ),
            child: Icon(
              Icons.mark_email_read_outlined,
              size: 28,
              color: palette.successText,
            ),
          ),
          Text(
            'Check your inbox',
            style: AppTextStyles.bannerTitle.copyWith(
              color: palette.foreground,
            ),
          ),
          Text.rich(
            TextSpan(
              text: 'We sent a confirmation link to\n',
              children: [
                TextSpan(
                  text: email,
                  style: TextStyle(color: palette.foreground),
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: quiet,
          ),
          Text(
            "Open it on this phone to finish. If you don't see it, look in your "
            'spam folder.',
            textAlign: TextAlign.center,
            style: quiet,
          ),
          const SizedBox(height: AppSpace.xs),
          OutlinedButton(
            onPressed: onChangeEmail,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.tapTarget),
            ),
            child: const Text('Use a different email'),
          ),
          AuthSwitchLink(
            question: 'Already confirmed?',
            answer: 'Sign in',
            onTap: onSignIn,
          ),
        ],
      ),
    );
  }
}
