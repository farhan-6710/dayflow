import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/data/theme_store.dart';
import 'package:dayflow/features/menu/menu_row.dart';
import 'package:dayflow/features/settings/settings_screen.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// The lower part of both menus: dark mode, Settings and, at the bottom, Sign
/// out.
class MenuPreferences extends StatelessWidget {
  const MenuPreferences({super.key});

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return Column(
      children: [
        const _DarkModeRow(),
        MenuRow(
          icon: AppIcons.settings,
          label: 'Settings',
          note: 'Appearance, email and password',
          onTap: () {
            navigator.pop();
            navigator.push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            );
          },
        ),
        const Spacer(),
        const Divider(height: AppSpace.xxl),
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

/// Switches the theme without leaving the menu.
class _DarkModeRow extends StatelessWidget {
  const _DarkModeRow();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    void toggle() =>
        theme.choose(isDark ? ThemeChoice.light : ThemeChoice.dark);
    return MenuRow(
      icon: AppIcons.darkMode,
      label: 'Dark mode',
      note: 'Use the dark theme',
      onTap: toggle,
      trailing: Switch(value: isDark, onChanged: (_) => toggle()),
    );
  }
}
