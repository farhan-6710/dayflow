import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/models/profile.dart';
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

/// What deleting the account takes away, and the button that does it. It asks
/// for the password, or for the email when there is none.
class DeleteAccountCard extends StatefulWidget {
  const DeleteAccountCard({super.key});

  @override
  State<DeleteAccountCard> createState() => _DeleteAccountCardState();
}

class _DeleteAccountCardState extends State<DeleteAccountCard> {
  final _formKey = GlobalKey<FormState>();
  final _proof = TextEditingController();
  bool _isDeleting = false;

  @override
  void dispose() {
    _proof.dispose();
    super.dispose();
  }

  Future<void> _delete(Profile profile) async {
    if (!_formKey.currentState!.validate()) return;
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete your account?',
      message: 'Everything in ${profile.email} is deleted for good.',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;
    setState(() => _isDeleting = true);
    await saveWithToast(
      context,
      () => deleteAccount(password: profile.hasPassword ? _proof.text : null),
      done: 'Account deleted',
      savingText: 'Deleting your account',
    );
    if (mounted) setState(() => _isDeleting = false);
  }

  Widget _proofField(Profile profile) {
    final needsPassword = profile.hasPassword;
    return AppTextField(
      label: needsPassword ? 'Your password' : 'Type your email to confirm',
      controller: _proof,
      obscure: needsPassword,
      isEnabled: !profile.isDemo,
      validator: (text) {
        if (needsPassword) return requiredField('Your password')(text);
        final isSame = text!.trim().toLowerCase() == profile.email;
        return isSame ? null : 'Type ${profile.email}';
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListenableBuilder(
      listenable: AppDataScope.of(context).profile,
      builder: (context, _) {
        final profile = AppDataScope.of(context).profile.data;
        // Just signed out, and this page is closing
        if (profile == null) return const SizedBox.shrink();
        final isOff = _isDeleting || profile.isDemo;
        return SectionCard(
          title: 'Delete my account',
          summary: 'This cannot be undone',
          bodyPadding: SectionCard.formPadding,
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpace.md,
                children: [
                  Text(
                    'Your login and your workspace are deleted for good: '
                    'clients, projects, meetings, chats, notes, tasks, to-dos and '
                    'reminders. Your clients lose access to their projects.\n\n'
                    "What you added to a freelancer's project stays there.",
                    style: AppTextStyles.body.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                  if (profile.isDemo) const DemoAccountNote(),
                  _proofField(profile),
                  OutlinedButton(
                    onPressed: isOff ? null : () => _delete(profile),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.destructive,
                    ),
                    child: LoadingButtonLabel(
                      'Delete my account',
                      isLoading: _isDeleting,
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
