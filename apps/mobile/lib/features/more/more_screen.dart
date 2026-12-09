import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/more_menu.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/more/menu_group.dart';
import 'package:dayflow/features/more/profile_card.dart';
import 'package:dayflow/features/more/theme_selector_card.dart';
import 'package:dayflow/models/menu_item.dart';
import 'package:dayflow/models/portal.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// Profile, menu rows, portals and the Light / Dark theme choice. Used by
/// both portals; [portal] says which one is showing it.
class MoreScreen extends StatelessWidget {
  const MoreScreen({
    super.key,
    required this.portal,
    required this.items,
    required this.onOpenPortal,
  });

  final Portal portal;
  final List<MenuItem> items;

  /// Switches to the other portal.
  final ValueChanged<Portal> onOpenPortal;

  void _open(BuildContext context, MenuItem item) {
    final route = item.route;
    final target = item.portal;
    if (route != null) {
      Navigator.of(context).pushNamed(route);
    } else if (target == portal) {
      showAppToast(context, "You're already in the ${item.title}");
    } else if (target != null) {
      onOpenPortal(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppDataScope.of(context).account.settings;
    return PageScaffold(
      title: 'More',
      children: [
        const ProfileCard(),
        const SizedBox(height: AppSpace.lg),
        MenuGroup(
          items: items,
          trailing: Icons.chevron_right_rounded,
          onTap: (item) => _open(context, item),
        ),
        const SizedBox(height: AppSpace.lg),
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpace.xs,
            bottom: AppSpace.sm,
          ),
          child: Text(
            'Portals',
            style: AppTextStyles.bodySmall.copyWith(
              color: context.palette.foreground,
            ),
          ),
        ),
        MenuGroup(
          items: MoreMenu.portals,
          trailing: Icons.open_in_new_rounded,
          onTap: (item) => _open(context, item),
        ),
        const SizedBox(height: AppSpace.lg),
        ValueListenableBuilder(
          valueListenable: settings,
          builder: (context, value, _) => ThemeSelectorCard(
            mode: value.themeMode,
            onChanged: (mode) =>
                settings.value = value.copyWith(themeMode: mode),
          ),
        ),
      ],
    );
  }
}
