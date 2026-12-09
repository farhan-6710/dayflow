import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/dashboard/change_badge.dart';
import 'package:dayflow/features/dashboard/completion_data.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// Totals for the chosen month and the one before, plus the change badge.
class CompletionLegend extends StatelessWidget {
  const CompletionLegend({super.key, required this.data});

  final CompletionData data;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final change = data.changePercent;
    return Row(
      children: [
        Expanded(
          child: _LegendItem(
            color: palette.chartAccent,
            value: '${data.completedTotal}',
            label: 'Completed',
          ),
        ),
        Expanded(
          child: _LegendItem(
            color: palette.chartPrevious,
            value: '${data.previousTotal}',
            label: 'Previous',
          ),
        ),
        if (change != null) ChangeBadge(percent: change),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.value,
    required this.label,
  });

  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: AppSpace.sm,
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            Text(
              value,
              style: AppTextStyles.body.copyWith(
                fontSize: 16,
                color: palette.foreground,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: AppSpace.lg),
          child: Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: palette.mutedForeground,
            ),
          ),
        ),
      ],
    );
  }
}
