import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/loading_button_label.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// Sets a new sign-in password, typed twice.
class PasswordCard extends StatefulWidget {
  const PasswordCard({super.key});

  @override
  State<PasswordCard> createState() => _PasswordCardState();
}

class _PasswordCardState extends State<PasswordCard> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final saved = await saveWithToast(
      context,
      () => updatePassword(_password.text),
      done: 'Password changed',
      savingText: 'Changing password',
    );
    if (!mounted) return;
    if (saved) {
      _password.clear();
      _confirm.clear();
    }
    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Password',
      summary: 'Change the password you sign in with',
      bodyPadding: SectionCard.formPadding,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.md,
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
                    validator: requiredField('New password'),
                  ),
                  AppTextField(
                    label: 'Confirm password',
                    controller: _confirm,
                    obscure: true,
                    validator: (value) => value == _password.text
                        ? null
                        : "Passwords don't match",
                  ),
                ],
              ),
            ),
            OutlinedButton(
              onPressed: _isSaving ? null : _save,
              child: LoadingButtonLabel(
                'Change password',
                isLoading: _isSaving,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
