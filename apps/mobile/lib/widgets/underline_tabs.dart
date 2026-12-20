import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_motion.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/surfaces.dart';
import 'package:dayflow/widgets/underline_tab.dart';

/// Section tabs on a divider line, like the web's `UnderlineTabs`. The line of
/// the selected tab slides along. The row scrolls sideways when the labels
/// don't fit.
class UnderlineTabs extends StatelessWidget {
  const UnderlineTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;

  /// The index of the selected label.
  final int selected;
  final ValueChanged<int> onSelect;

  /// As wide as its label, measured so the line knows where to go.
  static double _widthOf(BuildContext context, String label) {
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(context).style.merge(AppTextStyles.label),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = text.width.ceilToDouble() + AppSpace.md * 2;
    text.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final widths = [for (final label in labels) _widthOf(context, label)];
    // Full width, so the divider line spans its card or page.
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.palette.border)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Stack(
          children: [
            Row(
              children: [
                for (final (index, label) in labels.indexed)
                  UnderlineTab(
                    label: label,
                    width: widths[index],
                    selected: index == selected,
                    onTap: () => onSelect(index),
                  ),
              ],
            ),
            AnimatedPositioned(
              duration: AppMotion.slideOf(context),
              curve: AppMotion.slideCurve,
              left: widths.take(selected).fold<double>(0, (sum, w) => sum + w),
              width: widths[selected],
              bottom: 0,
              height: 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: brandGradient,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
