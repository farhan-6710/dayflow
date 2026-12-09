import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/features/settings/settings_card.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// The sign-in email, and a field to change it. On web this sends
/// verification links; here the change applies at once, in memory.
class EmailCard extends StatefulWidget {
  const EmailCard({super.key});

  @override
  State<EmailCard> createState() => _EmailCardState();
}

class _EmailCardState extends State<EmailCard> {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  final _formKey = GlobalKey<FormState>();
  final _newEmail = TextEditingController();

  @override
  void dispose() {
    _newEmail.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final email = (value ?? '').trim();
    if (!_email.hasMatch(email)) return 'Enter an email like name@company.com';
    final current = AppDataScope.of(context).account.profile.value.email;
    return email.toLowerCase() == current ? 'This is already your email' : null;
  }

  Future<void> _change() async {
    if (!_formKey.currentState!.validate()) {
      showAppToast(context, 'Enter a new email address');
      return;
    }
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Change your email?',
      message:
          'We will email a confirmation link. You sign in with '
          '${_newEmail.text.trim()} once it is confirmed.',
      confirmLabel: 'Change email',
    );
    if (!confirmed || !mounted) return;
    try {
      await AppDataScope.of(context).auth.updateEmail(_newEmail.text);
      _newEmail.clear();
      if (mounted) showAppToast(context, 'Check your inbox to confirm');
    } catch (e) {
      if (mounted) showAppToast(context, AuthService.messageFor(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = AppDataScope.of(context).account.profile;
    return SettingsCard(
      title: 'Email',
      description: 'The address you sign in with.',
      children: [
        ValueListenableBuilder(
          valueListenable: profile,
          builder: (context, value, _) => Text(
            'Current email: ${value.email}',
            style: AppTextStyles.body.copyWith(
              color: context.palette.foreground,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        Form(
          key: _formKey,
          child: AppTextField(
            label: 'New email',
            controller: _newEmail,
            keyboardType: TextInputType.emailAddress,
            validator: _validate,
          ),
        ),
        OutlinedButton(onPressed: _change, child: const Text('Change email')),
      ],
    );
  }
}
