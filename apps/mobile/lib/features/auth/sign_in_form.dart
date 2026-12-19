import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/demo_account.dart';
import 'package:dayflow/features/auth/forgot_password_link.dart';
import 'package:dayflow/features/auth/password_field.dart';
import 'package:dayflow/features/auth/sign_in_actions.dart';
import 'package:dayflow/features/auth/sign_up_form.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';
import 'package:dayflow/widgets/sheet_form.dart';

/// Email and password, then the sign-in buttons. The app opens by itself once
/// someone is signed in.
class SignInForm extends StatefulWidget {
  const SignInForm({super.key});

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isBusy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Runs one sign-in with the buttons off, and toasts a failure.
  Future<void> _run(Future<void> Function() signIn) async {
    setState(() => _isBusy = true);
    await saveWithToast(context, signIn);
    if (mounted) setState(() => _isBusy = false);
  }

  void _signIn() {
    if (!_formKey.currentState!.validate()) return;
    _run(() => login(_email.text, _password.text));
  }

  @override
  Widget build(BuildContext context) {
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
          PasswordField(controller: _password),
          const SizedBox(height: AppSpace.xs),
          const ForgotPasswordLink(),
          const SizedBox(height: AppSpace.sm),
          SignInActions(
            isBusy: _isBusy,
            onSignIn: _signIn,
            onGoogle: () => _run(startGoogleLogin),
            onDemo: () =>
                _run(() => login(DemoAccount.email, DemoAccount.password)),
            onCreateAccount: () => showFormSheet(
              context,
              title: 'Create an account',
              form: const SignUpForm(),
            ),
          ),
        ],
      ),
    );
  }
}
