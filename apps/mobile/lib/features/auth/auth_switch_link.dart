import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The last line of a form: "New here? Create an account".
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.question,
    required this.answer,
    required this.onTap,
  });

  final String question;
  final String answer;

  /// Null turns it off.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(
        question,
        style: AppTextStyles.label.copyWith(
          color: context.palette.mutedForeground,
        ),
      ),
      TextButton(
        onPressed: onTap,
        child: Text(
          answer,
          style: AppTextStyles.label.copyWith(
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    ],
  );
}
