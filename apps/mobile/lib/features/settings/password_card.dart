import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/demo_account_note.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:dayflow/widgets/loading_button_label.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// Changes the sign-in password: the old one, then the new one twice. An
/// account that only used Google has no old one, and sets its first.
class PasswordCard extends StatefulWidget {
  const PasswordCard({super.key});

  @override
  State<PasswordCard> createState() => _PasswordCardState();
}

class _PasswordCardState extends State<PasswordCard> {
  final _formKey = GlobalKey<FormState>();
  final _oldPassword = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    for (final field in [_oldPassword, _password, _confirm]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final hasPassword = AppDataScope.of(context).profile.data!.hasPassword;
    setState(() => _isSaving = true);
    final saved = await saveWithToast(
      context,
      () => updatePassword(
        _password.text,
        oldPassword: hasPassword ? _oldPassword.text : null,
      ),
      done: hasPassword ? 'Password changed' : 'Password set',
      savingText: hasPassword ? 'Changing password' : 'Setting password',
    );
    if (!mounted) return;
    if (saved) {
      for (final field in [_oldPassword, _password, _confirm]) {
        field.clear();
      }
    }
    setState(() => _isSaving = false);
  }

  String? _sameAsNew(String? value) =>
      value == _password.text ? null : "Passwords don't match";

  Widget _passwordField(
    String label,
    TextEditingController controller,
    bool isEnabled, {
    FormFieldValidator<String>? validator,
  }) => AppTextField(
    label: label,
    controller: controller,
    obscure: true,
    isEnabled: isEnabled,
    validator: validator ?? requiredField(label),
  );

  @override
  Widget build(BuildContext context) {
    final profile = AppDataScope.of(context).profile;
    return ListenableBuilder(
      listenable: profile,
      builder: (context, _) {
        final hasPassword = profile.data?.hasPassword ?? false;
        final isDemo = profile.data?.isDemo ?? false;
        return SectionCard(
          title: 'Password',
          summary: hasPassword
              ? 'Change the password you sign in with'
              : 'Add one to sign in with your email too',
          bodyPadding: SectionCard.formPadding,
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpace.md,
                children: [
                  if (isDemo) const DemoAccountNote(),
                  if (hasPassword)
                    _passwordField('Old password', _oldPassword, !isDemo),
                  _passwordField('New password', _password, !isDemo),
                  _passwordField(
                    'Confirm password',
                    _confirm,
                    !isDemo,
                    validator: _sameAsNew,
                  ),
                  OutlinedButton(
                    onPressed: _isSaving || isDemo ? null : _save,
                    child: LoadingButtonLabel(
                      hasPassword ? 'Change password' : 'Set password',
                      isLoading: _isSaving,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
