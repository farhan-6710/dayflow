import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/app/nav_item.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_motion.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/surfaces.dart';

/// The rounded bottom bar. The selected tab stands out in the text colour, and
/// its tile slides along. The others are muted.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.current,
    required this.onSelect,
  });

  final AppTab current;
  final ValueChanged<AppTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        border: Border(top: BorderSide(color: palette.border)),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: cardShadow(palette),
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
          child: Stack(
            children: [
              Positioned.fill(child: _Tile(index: current.index)),
              Row(
                children: [
                  for (final tab in AppTab.values)
                    Expanded(
                      child: NavItem(
                        tab: tab,
                        selected: tab == current,
                        onTap: () => onSelect(tab),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The tile behind the selected tab.
class _Tile extends StatelessWidget {
  const _Tile({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final count = AppTab.values.length;
    return AnimatedAlign(
      duration: AppMotion.slideOf(context),
      curve: AppMotion.slideCurve,
      alignment: Alignment(2 * index / (count - 1) - 1, 0),
      child: FractionallySizedBox(
        widthFactor: 1 / count,
        child: Center(
          child: Container(
            // Wide enough for "Reminders"
            width: AppSizes.navItem + AppSpace.sm,
            height: AppSizes.navItem,
            decoration: BoxDecoration(
              color: context.palette.foreground,
              borderRadius: BorderRadius.circular(AppRadius.tile),
            ),
          ),
        ),
      ),
    );
  }
}
