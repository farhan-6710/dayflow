import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// Changes the display name shown across the app.
class ProfileEditCard extends StatefulWidget {
  const ProfileEditCard({super.key});

  @override
  State<ProfileEditCard> createState() => _ProfileEditCardState();
}

class _ProfileEditCardState extends State<ProfileEditCard> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: AppDataScope.of(context).account.profile.value.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      showAppToast(context, 'Enter a display name');
      return;
    }
    await saveWithToast(
      context,
      () => AppDataScope.of(context).account.saveName(_name.text.trim()),
      done: 'Profile updated',
      failed: 'Could not save your profile',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.md,
          children: [
            const AppSectionHeader(title: 'Profile'),
            AppTextField(
              label: 'Display name',
              controller: _name,
              validator: requiredField('Display name'),
            ),
            FilledButton(onPressed: _save, child: const Text('Save profile')),
          ],
        ),
      ),
    );
  }
}
