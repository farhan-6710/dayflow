import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/models/profile.dart';
import 'package:dayflow/services/profile_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/demo_account_note.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:dayflow/widgets/loading_button_label.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// Changes the display name shown across the app.
class ProfileEditCard extends StatefulWidget {
  const ProfileEditCard({super.key, required this.profile});

  final Profile profile;

  @override
  State<ProfileEditCard> createState() => _ProfileEditCardState();
}

class _ProfileEditCardState extends State<ProfileEditCard> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  bool _isSaving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = AppDataScope.of(context).profile;
    setState(() => _isSaving = true);
    final saved = await saveWithToast(
      context,
      () => updateName(_name.text.trim()),
      done: 'Profile updated',
      savingText: 'Saving profile',
    );
    if (saved) await profile.load();
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = widget.profile.isDemo;
    return SectionCard(
      title: 'Your name',
      summary: 'Clients see it when you join a meeting',
      bodyPadding: SectionCard.formPadding,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.md,
            children: [
              if (isDemo) const DemoAccountNote(),
              AppTextField(
                label: 'Display name',
                controller: _name,
                isEnabled: !isDemo,
                validator: requiredField('Display name'),
              ),
              FilledButton(
                onPressed: _isSaving || isDemo ? null : _save,
                child: LoadingButtonLabel('Save profile', isLoading: _isSaving),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
