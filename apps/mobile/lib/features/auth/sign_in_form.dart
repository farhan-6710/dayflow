import 'package:dayflow/constants/demo_account.dart';
import 'package:dayflow/features/auth/auth_error.dart';
import 'package:dayflow/features/auth/other_sign_in_options.dart';
import 'package:dayflow/features/auth/auth_switch_link.dart';
import 'package:dayflow/features/auth/auth_submit_button.dart';
import 'package:dayflow/features/auth/forgot_password_link.dart';
import 'package:dayflow/features/auth/password_field.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Email and password, and the other ways in. The app opens by itself once
/// someone is signed in.
class SignInForm extends StatefulWidget {
  const SignInForm({
    super.key,
    required this.email,
    required this.onCreateAccount,
  });

  final TextEditingController email;
  final VoidCallback onCreateAccount;

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  /// Runs one sign-in with the buttons off, and says why it failed.
  Future<void> _run(Future<void> Function() signIn) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    String? problem;
    try {
      await signIn();
    } catch (e) {
      debugPrint('Signing in failed: $e');
      problem = errorMessage(e);
    }
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _error = problem;
    });
  }

  void _signIn() {
    if (!_formKey.currentState!.validate()) return;
    _run(() async {
      await login(widget.email.text.trim(), _password.text);
      // Now the phone may offer to keep the password
      TextInput.finishAutofillContext();
    });
  }

  void _openDemo() =>
      _run(() => login(DemoAccount.email, DemoAccount.password));

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              label: 'Email',
              hint: 'you@company.com',
              controller: widget.email,
              validator: requiredField('Email'),
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            const SizedBox(height: AppSpace.lg),
            PasswordField(controller: _password, onSubmitted: _signIn),
            const Align(
              alignment: Alignment.centerRight,
              child: ForgotPasswordLink(),
            ),
            AuthError(_error),
            AuthSubmitButton(
              label: 'Sign in',
              isLoading: _isLoading,
              onPressed: _signIn,
            ),
            OtherSignInOptions(
              onGoogle: _isLoading ? null : () => _run(startGoogleLogin),
              onDemo: _isLoading ? null : _openDemo,
            ),
            AuthSwitchLink(
              question: 'New here?',
              answer: 'Create an account',
              onTap: _isLoading ? null : widget.onCreateAccount,
            ),
          ],
        ),
      ),
    );
  }
}
