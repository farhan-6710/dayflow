import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/nav_destination.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// The rounded bottom bar of either portal. The selected tab gets a dark tile.
class AppBottomNav<T extends NavDestination> extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.tabs,
    required this.current,
    required this.onSelect,
  });

  final List<T> tabs;
  final T current;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: palette.border)),
        boxShadow: AppShadows.card,
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AppSpace.sm),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.md,
            AppSpace.sm,
            AppSpace.md,
            0,
          ),
          child: Row(
            children: [
              for (final tab in tabs)
                Expanded(
                  child: _NavItem(
                    destination: tab,
                    selected: tab == current,
                    onTap: () => onSelect(tab),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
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
    // The selected More tab swaps its lines for three dots, as in the reference.
    final icon = selected ? destination.selectedIcon : destination.icon;
    return Semantics(
      button: true,
      selected: selected,
      label: destination.tabLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Center(
          heightFactor: 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: AppSizes.navItem,
            height: AppSizes.navItem,
            decoration: BoxDecoration(
              color: selected ? palette.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.tile),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: color),
                const SizedBox(height: 3),
                Text(
                  destination.tabLabel,
                  maxLines: 1,
                  style: AppTextStyles.navLabel.copyWith(color: color),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
