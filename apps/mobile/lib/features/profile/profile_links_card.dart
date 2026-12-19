import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/settings/settings_screen.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';

/// Two rows: Settings and Sign out.
class ProfileLinksCard extends StatelessWidget {
  const ProfileLinksCard({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = AppTextStyles.body.copyWith(color: palette.foreground);
    return AppCard(
      child: Column(
        children: [
          ListTile(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
            leading: Icon(Icons.settings_outlined, color: palette.foreground),
            title: Text('Settings', style: style),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: palette.foreground,
            ),
          ),
          const Divider(indent: AppSpace.lg, endIndent: AppSpace.lg),
          ListTile(
            // The app then shows Sign in
            onTap: logout,
            leading: Icon(Icons.logout_rounded, color: palette.foreground),
            title: Text('Sign out', style: style),
          ),
        ],
      ),
    );
  }
}
