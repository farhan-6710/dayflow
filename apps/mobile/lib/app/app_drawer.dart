import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/nav_destination.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/brand_title.dart';

/// Lists every destination of a portal, in the web sidebar's look, then
/// Sign out. In the workspace it is the only way to Daily Reminders.
class AppDrawer<T extends NavDestination> extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.destinations,
    required this.current,
    required this.onSelect,
  });

  final List<T> destinations;
  final T current;
  final ValueChanged<T> onSelect;

  /// The app then shows Sign in (it follows the session).
  Future<void> _signOut(BuildContext context) async {
    try {
      await AppDataScope.of(context).auth.signOut();
    } catch (e) {
      debugPrint('Sign out failed: $e');
      if (context.mounted) {
        showAppToast(context, 'Could not sign out. Try again.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Drawer(
      backgroundColor: palette.card,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.md),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpace.xs,
                AppSpace.sm,
                0,
                AppSpace.lg,
              ),
              child: BrandTitle(),
            ),
            for (final destination in destinations)
              _DrawerRow(
                destination: destination,
                selected: destination == current,
                onTap: () => onSelect(destination),
              ),
            const Divider(height: AppSpace.xxl),
            ListTile(
              onTap: () => _signOut(context),
              leading: Icon(Icons.logout_rounded, color: palette.foreground),
              title: Text(
                'Sign out',
                style: AppTextStyles.body.copyWith(color: palette.foreground),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.control),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerRow extends StatelessWidget {
  const _DrawerRow({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = selected ? palette.primaryForeground : palette.foreground;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.xs),
      child: Material(
        color: selected ? palette.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: ListTile(
          onTap: onTap,
          selected: selected,
          leading: Icon(destination.icon, color: color),
          title: Text(
            destination.drawerLabel,
            style: AppTextStyles.body.copyWith(color: color),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
        ),
      ),
    );
  }
}
