import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/demo_account.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/auth/forgot_password_link.dart';
import 'package:dayflow/features/auth/sign_in_actions.dart';
import 'package:dayflow/features/auth/sign_up_form.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// Email and password with a show/hide toggle, then the sign-in buttons.
/// A successful sign-in opens the app (it follows the Supabase session).
class SignInForm extends StatefulWidget {
  const SignInForm({super.key});

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _passwordHidden = true;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Runs one auth call with the buttons off, and toasts a failure.
  Future<void> _run(Future<void> Function(AuthService auth) call) async {
    setState(() => _busy = true);
    try {
      await call(AppDataScope.of(context).auth);
    } catch (e) {
      if (mounted) showAppToast(context, AuthService.messageFor(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _signIn() {
    if (!_formKey.currentState!.validate()) {
      showAppToast(context, 'Enter your email and password');
      return;
    }
    _run((auth) => auth.signInWithEmail(_email.text, _password.text));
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
          const ForgotPasswordLink(),
          const SizedBox(height: AppSpace.sm),
          SignInActions(
            busy: _busy,
            onSignIn: _signIn,
            onGoogle: () => _run((auth) => auth.signInWithGoogle()),
            onDemo: () => _run(
              (auth) =>
                  auth.signInWithEmail(DemoAccount.email, DemoAccount.password),
            ),
            onCreateAccount: () => showSignUpSheet(context),
          ),
        ],
      ),
    );
  }
}
