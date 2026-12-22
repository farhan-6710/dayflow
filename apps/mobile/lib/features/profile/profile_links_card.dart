import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/features/menu/menu_row.dart';
import 'package:dayflow/features/settings/settings_screen.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:material_ui/material_ui.dart';

/// Settings and Sign out.
class ProfileLinksCard extends StatelessWidget {
  const ProfileLinksCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Account',
      summary: 'How you sign in, and how the app looks',
      bodyPadding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
      children: [
        MenuRow(
          icon: AppIcons.settings,
          label: 'Settings',
          note: 'Appearance, email and password',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
          ),
        ),
        const MenuRow(
          icon: AppIcons.signOut,
          label: 'Sign out',
          note: 'Only on this phone',
          onTap: logout,
        ),
      ],
    );
  }
}
