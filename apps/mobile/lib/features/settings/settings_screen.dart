import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/settings/email_card.dart';
import 'package:dayflow/features/settings/password_card.dart';
import 'package:dayflow/features/settings/preference_cards.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';

/// Preferences, appearance, email and password. The profile is on Account.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DetailScaffold(
      title: 'Settings',
      children: [
        PreferenceCards(),
        SizedBox(height: AppSpace.lg),
        EmailCard(),
        SizedBox(height: AppSpace.lg),
        PasswordCard(),
      ],
    );
  }
}
