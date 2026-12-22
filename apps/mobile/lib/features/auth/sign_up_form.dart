import 'package:dayflow/features/auth/auth_error.dart';
import 'package:dayflow/features/auth/auth_switch_link.dart';
import 'package:dayflow/features/auth/auth_submit_button.dart';
import 'package:dayflow/features/auth/password_field.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Create an account: name, email and password.
class SignUpForm extends StatefulWidget {
  const SignUpForm({
    super.key,
    required this.email,
    required this.onMustConfirm,
    required this.onSignIn,
  });

  final TextEditingController email;

  /// The account waits for the link in the email.
  final VoidCallback onMustConfirm;
  final VoidCallback onSignIn;

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _password = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final mustConfirm = await signup(
        _name.text.trim(),
        widget.email.text.trim(),
        _password.text,
      );
      TextInput.finishAutofillContext();
      // Otherwise the app opens by itself
      if (mustConfirm && mounted) return widget.onMustConfirm();
    } catch (e) {
      debugPrint('Signing up failed: $e');
      if (mounted) setState(() => _error = errorMessage(e));
    }
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpace.lg,
          children: [
            AppTextField(
              label: 'Full name',
              controller: _name,
              validator: requiredField('Full name'),
              autofillHints: const [AutofillHints.name],
            ),
            AppTextField(
              label: 'Email',
              hint: 'you@company.com',
              controller: widget.email,
              validator: requiredField('Email'),
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
            ),
            PasswordField(
              controller: _password,
              isNew: true,
              onSubmitted: _create,
            ),
            AuthError(_error),
            AuthSubmitButton(
              label: 'Create account',
              isLoading: _isLoading,
              onPressed: _create,
            ),
            AuthSwitchLink(
              question: 'Already have an account?',
              answer: 'Sign in',
              onTap: _isLoading ? null : widget.onSignIn,
            ),
          ],
        ),
      ),
    );
  }
}
