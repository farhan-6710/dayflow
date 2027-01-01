import 'package:dayflow/features/menu/menu_drawer.dart';
import 'package:dayflow/features/menu/switch_portal_row.dart';
import 'package:dayflow/features/profile/profile_screen.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// The menu of the client portal: who is signed in, the way back to the own
/// workspace, and the preferences.
class PortalMenu extends StatelessWidget {
  const PortalMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return MenuDrawer(
      hasToday: false,
      onOpenProfile: () {
        navigator.pop();
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => const ProfileScreen(title: 'Profile'),
          ),
        );
      },
      rows: const [
        SwitchPortalRow(),
        Divider(height: AppSpace.xxl),
      ],
    );
  }
}
