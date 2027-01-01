import 'package:dayflow/features/menu/menu_header.dart';
import 'package:dayflow/features/menu/menu_preferences.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// The sheet of the menu that slides in from the right: who is signed in, its
/// [rows], and the preferences with Sign out at the bottom.
class MenuDrawer extends StatelessWidget {
  const MenuDrawer({
    super.key,
    required this.hasToday,
    required this.onOpenProfile,
    required this.rows,
  });

  static const double _width = 316;

  /// Whether the top shows how today is going.
  final bool hasToday;
  final VoidCallback onOpenProfile;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Drawer(
      width: _width,
      backgroundColor: palette.card,
      // Square corners, and a thin line where the sheet meets the page
      shape: Border(left: BorderSide(color: palette.border)),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: MenuHeader(hasToday: hasToday, onOpenProfile: onOpenProfile),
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
                  ...rows,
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
