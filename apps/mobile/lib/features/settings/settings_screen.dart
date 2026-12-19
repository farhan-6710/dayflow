import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/settings/email_card.dart';
import 'package:dayflow/features/settings/password_card.dart';
import 'package:dayflow/features/settings/appearance_card.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// Appearance, email and password. The name is on Profile.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PageScaffold(
      title: 'Settings',
      children: [
        AppearanceCard(),
        SizedBox(height: AppSpace.lg),
        EmailCard(),
        SizedBox(height: AppSpace.lg),
        PasswordCard(),
      ],
    );
  }
}
