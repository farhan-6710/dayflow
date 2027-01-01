import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/demo_account_note.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:dayflow/widgets/loading_button_label.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The sign-in email, and a field to change it.
class EmailCard extends StatefulWidget {
  const EmailCard({super.key});

  @override
  State<EmailCard> createState() => _EmailCardState();
}

class _EmailCardState extends State<EmailCard> {
  final _formKey = GlobalKey<FormState>();
  final _newEmail = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _newEmail.dispose();
    super.dispose();
  }

  /// The email only changes once the links in both inboxes are opened.
  Future<void> _change() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _newEmail.text.trim();
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Change your email?',
      message:
          'We will send a link to your current email and to $email. '
          'Your email changes after you open both.',
      confirmLabel: 'Change email',
    );
    if (!confirmed || !mounted) return;
    setState(() => _isSaving = true);
    final saved = await saveWithToast(
      context,
      () => updateEmail(email),
      done: 'Links sent. Check both inboxes',
      savingText: 'Sending links',
      item: email,
    );
    if (!mounted) return;
    if (saved) _newEmail.clear();
    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final profile = AppDataScope.of(context).profile;
    return SectionCard(
      title: 'Email',
      summary: 'The address you sign in with',
      bodyPadding: SectionCard.formPadding,
      children: [
        ListenableBuilder(
          listenable: profile,
          builder: (context, _) {
            final isDemo = profile.data?.isDemo ?? false;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.md,
              children: [
                Text(
                  'Current email: ${profile.data?.email ?? ''}',
                  style: AppTextStyles.body.copyWith(
                    color: context.palette.foreground,
                  ),
                ),
                if (isDemo) const DemoAccountNote(),
                Form(
                  key: _formKey,
                  child: AppTextField(
                    label: 'New email',
                    controller: _newEmail,
                    isEnabled: !isDemo,
                    keyboardType: TextInputType.emailAddress,
                    validator: requiredField('New email'),
                  ),
                ),
                OutlinedButton(
                  onPressed: _isSaving || isDemo ? null : _change,
                  child: LoadingButtonLabel(
                    'Change email',
                    isLoading: _isSaving,
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
