import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_motion.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_icon.dart';
import 'package:material_ui/material_ui.dart';

/// One tab of the bottom bar: its icon and name. The tile behind it belongs to
/// the bar.
class NavItem extends StatelessWidget {
  const NavItem({
    super.key,
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final AppTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: tab.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: AppSizes.navItem,
          // Animates being chosen, not the colours, as in `PageTopBar`
          child: TweenAnimationBuilder<double>(
            duration: AppMotion.slideOf(context),
            tween: Tween(end: selected ? 1 : 0),
            builder: (context, chosen, _) {
              final color = Color.lerp(
                palette.mutedForeground,
                palette.background,
                chosen,
              )!;
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(tab.icon, size: 24, color: color),
                  const SizedBox(height: 3),
                  Text(
                    tab.label,
                    maxLines: 1,
                    style: AppTextStyles.navLabel.copyWith(color: color),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
