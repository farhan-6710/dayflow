import 'package:material_ui/material_ui.dart';

import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// Opens the web's forgot-password form in the browser. The reset link it
/// sends and the new password both stay in that browser, as on web.
class ForgotPasswordLink extends StatelessWidget {
  const ForgotPasswordLink({super.key});

  Future<void> _open(BuildContext context) async {
    final opened = await SafeLink.open(AuthService.forgotPasswordUrl);
    if (!opened && context.mounted) {
      showAppToast(context, 'Could not open the browser');
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => _open(context),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        foregroundColor: context.palette.mutedForeground,
      ),
      child: Text(
        'Forgot password?',
        style: AppTextStyles.label.copyWith(
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
