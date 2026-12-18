import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// Opens Create an account in a sheet, as web's sign-up form.
Future<void> showSignUpSheet(BuildContext context) => showFormSheet<void>(
  context,
  title: 'Create an account',
  form: const _SignUpForm(),
);

/// The login service's minimum, as on web.
const _minPasswordLength = 6;

class _SignUpForm extends StatefulWidget {
  const _SignUpForm();

  @override
  State<_SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<_SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Stays open on failure so nothing typed is lost. With email confirmation
  /// on, a link is emailed that opens the app signed in.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      showAppToast(context, 'Fix the highlighted fields first');
      return;
    }
    setState(() => _busy = true);
    try {
      final auth = AppDataScope.of(context).auth;
      final mustConfirm = await auth.signUp(
        _name.text,
        _email.text,
        _password.text,
      );
      if (!mounted) return;
      if (mustConfirm) {
        showAppToast(context, 'Check your email to confirm your account');
      }
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showAppToast(context, AuthService.messageFor(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        spacing: AppSpace.lg,
        children: [
          AppTextField(
            label: 'Full name',
            controller: _name,
            validator: requiredField('Full name'),
          ),
          AppTextField(
            label: 'Email',
            hint: 'you@company.com',
            controller: _email,
            validator: requiredField('Email'),
            keyboardType: TextInputType.emailAddress,
          ),
          AppTextField(
            label: 'Password',
            controller: _password,
            obscure: true,
            validator: (value) => (value ?? '').length < _minPasswordLength
                ? 'Use at least $_minPasswordLength characters'
                : null,
          ),
          SizedBox(
            width: double.infinity,
            height: AppSizes.tapTarget,
            child: FilledButton(
              onPressed: _busy ? null : _submit,
              child: const Text('Create account'),
            ),
          ),
        ],
      ),
    );
  }
}
