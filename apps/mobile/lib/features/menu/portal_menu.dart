import 'package:dayflow/features/menu/menu_header.dart';
import 'package:dayflow/features/menu/menu_preferences.dart';
import 'package:dayflow/features/menu/switch_portal_row.dart';
import 'package:dayflow/features/profile/profile_screen.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// The menu of the client portal: who is signed in, the way back to the own
/// workspace, and the preferences.
class PortalMenu extends StatelessWidget {
  const PortalMenu({super.key});

  static const double _width = 316;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final navigator = Navigator.of(context);
    return Drawer(
      width: _width,
      backgroundColor: palette.card,
      shape: Border(left: BorderSide(color: palette.border)),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MenuHeader(
              hasToday: false,
              onOpenProfile: () {
                navigator.pop();
                navigator.push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ProfileScreen(title: 'Profile'),
                  ),
                );
              },
            ),
          ),
          const SliverFillRemaining(
            hasScrollBody: false,
            child: SafeArea(
              top: false,
              left: false,
              minimum: EdgeInsets.all(AppSpace.md),
              child: Column(
                children: [
                  SwitchPortalRow(),
                  Divider(height: AppSpace.xxl),
                  Expanded(child: MenuPreferences()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
