import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_motion.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// One label of `UnderlineTabs`, which draws the line under it.
class UnderlineTab extends StatelessWidget {
  const UnderlineTab({
    super.key,
    required this.label,
    required this.width,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: width,
          height: AppSizes.tapTarget,
          child: Center(
            // Animates being chosen, not the colours, as in `PageTopBar`
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: selected ? 1 : 0),
              duration: AppMotion.slideOf(context),
              builder: (context, chosen, _) => Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: AppTextStyles.label.copyWith(
                  color: Color.lerp(
                    palette.mutedForeground,
                    palette.foreground,
                    chosen,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
