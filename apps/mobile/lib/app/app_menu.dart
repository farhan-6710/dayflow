import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/app/menu_header.dart';
import 'package:dayflow/app/menu_pages.dart';
import 'package:dayflow/app/menu_row.dart';
import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/settings/settings_screen.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';

/// The menu that slides in from the right: who is signed in, the main pages
/// with what is going on there, then the preferences and Sign out. In landscape
/// it is the way to every page.
class AppMenu extends StatelessWidget {
  const AppMenu({super.key, required this.current, required this.onSelect});

  static const double _width = 316;

  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final navigator = Navigator.of(context);

    void open(AppTab tab) {
      navigator.pop();
      onSelect(tab);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Light icons on the dark header
      value: SystemUiOverlayStyle.light,
      child: Drawer(
        width: _width,
        backgroundColor: palette.card,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
        ),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: MenuHeader(onOpenProfile: () => open(AppTab.profile)),
            ),
            // Fills the sheet, so Sign out sits at the bottom
            SliverFillRemaining(
              hasScrollBody: false,
              child: SafeArea(
                top: false,
                left: false,
                minimum: const EdgeInsets.all(AppSpace.md),
                child: Column(
                  children: [
                    MenuPages(current: current, onOpen: open),
                    const Divider(height: AppSpace.xxl),
                    const _DarkModeRow(),
                    MenuRow(
                      icon: AppIcons.settings,
                      label: 'Settings',
                      onTap: () {
                        navigator.pop();
                        navigator.push(
                          MaterialPageRoute<void>(
                            builder: (_) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                    const Spacer(),
                    const SizedBox(height: AppSpace.sm),
                    const MenuRow(
                      icon: AppIcons.signOut,
                      label: 'Sign out',
                      onTap: logout,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Switches the theme without leaving the menu.
class _DarkModeRow extends StatelessWidget {
  const _DarkModeRow();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeMode = AppDataScope.of(context).themeMode;
    void toggle() =>
        themeMode.value = isDark ? ThemeMode.light : ThemeMode.dark;
    return MenuRow(
      icon: AppIcons.darkMode,
      label: 'Dark mode',
      onTap: toggle,
      trailing: Switch(
        value: isDark,
        onChanged: (_) => toggle(),
        activeThumbColor: palette.primaryForeground,
        activeTrackColor: palette.primary,
      ),
    );
  }
}
