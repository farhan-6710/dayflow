import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/features/settings/settings_card.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// Sets a new sign-in password, at least eight characters, typed twice.
class PasswordCard extends StatefulWidget {
  const PasswordCard({super.key});

  @override
  State<PasswordCard> createState() => _PasswordCardState();
}

class _PasswordCardState extends State<PasswordCard> {
  static const _minLength = 8;
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _busy = false;
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      showAppToast(context, 'Fix the highlighted fields first');
      return;
    }
    setState(() => _busy = true);
    try {
      await AppDataScope.of(context).auth.updatePassword(_password.text);
      _password.clear();
      _confirm.clear();
      if (mounted) showAppToast(context, 'Password changed');
    } catch (e) {
      if (mounted) showAppToast(context, AuthService.messageFor(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      title: 'Password',
      description: 'Change the password you sign in with.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            spacing: AppSpace.lg,
            children: [
              AppTextField(
                label: 'New password',
                controller: _password,
                obscure: true,
                validator: (value) => (value ?? '').length < _minLength
                    ? 'Use at least $_minLength characters'
                    : null,
              ),
              AppTextField(
                label: 'Confirm password',
                controller: _confirm,
                obscure: true,
                validator: (value) =>
                    value == _password.text ? null : "Passwords don't match",
              ),
            ],
          ),
        ),
        OutlinedButton(
          onPressed: _busy ? null : _save,
          child: const Text('Change password'),
        ),
      ],
    );
  }
}
