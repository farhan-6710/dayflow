import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/sheet_form.dart';

/// Create an account: name, email and password.
class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key});

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// The emailed link opens the app signed in.
  Future<String> _save() async {
    final mustConfirm = await signup(_name.text, _email.text, _password.text);
    return mustConfirm
        ? 'Check your email to confirm your account'
        : 'Welcome to ${BrandManifest.name}';
  }

  @override
  Widget build(BuildContext context) {
    return SheetForm(
      onSave: _save,
      saveLabel: 'Create account',
      fields: [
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
          validator: requiredField('Password'),
        ),
      ],
    );
  }
}
