import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/features/assistant/assistant_button.dart';
import 'package:dayflow/features/menu/menu_header.dart';
import 'package:dayflow/features/menu/menu_pages.dart';
import 'package:dayflow/features/menu/menu_preferences.dart';
import 'package:dayflow/features/menu/menu_row.dart';
import 'package:dayflow/features/menu/switch_portal_row.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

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

    return Drawer(
      width: _width,
      backgroundColor: palette.card,
      // Square corners, and a thin line where the sheet meets the page
      shape: Border(left: BorderSide(color: palette.border)),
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
                  MenuRow(
                    icon: AppIcons.assistant,
                    label: 'Ask ${BrandManifest.assistantName}',
                    note: 'Your workspace assistant',
                    onTap: () {
                      navigator.pop();
                      openAssistant(context);
                    },
                  ),
                  const Divider(height: AppSpace.xxl),
                  const SwitchPortalRow(),
                  const Expanded(child: MenuPreferences()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
