import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/auth/sign_in_actions.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// Email and password with a show/hide toggle. Sign in checks the fields,
/// then checks them against the in-memory account (the demo account unless
/// Settings changed it), since there is no backend yet.
class SignInForm extends StatefulWidget {
  const SignInForm({super.key, required this.onContinue});

  /// Opens the app.
  final VoidCallback onContinue;

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _passwordHidden = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
    if (!_formKey.currentState!.validate()) {
      showAppToast(context, 'Enter your email and password');
      return;
    }
    final account = AppDataScope.of(context).account;
    if (!account.canSignIn(_email.text, _password.text)) {
      showAppToast(context, 'Wrong email or password. Try the demo account.');
      return;
    }
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppTextField(
            label: 'Email',
            hint: 'you@company.com',
            controller: _email,
            validator: requiredField('Email'),
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: AppSpace.lg),
          AppTextField(
            label: 'Password',
            controller: _password,
            validator: requiredField('Password'),
            obscure: _passwordHidden,
            suffix: IconButton(
              tooltip: _passwordHidden ? 'Show password' : 'Hide password',
              onPressed: () =>
                  setState(() => _passwordHidden = !_passwordHidden),
              icon: Icon(
                _passwordHidden
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: palette.mutedForeground,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          TextButton(
            onPressed: () => showAppToast(
              context,
              'Password reset comes with the real backend',
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              foregroundColor: palette.mutedForeground,
            ),
            child: Text(
              'Forgot password?',
              style: AppTextStyles.label.copyWith(
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          SignInActions(onSignIn: _signIn, onContinue: widget.onContinue),
        ],
      ),
    );
  }
}
