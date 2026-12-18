import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/metric.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';

/// Summary number cards, two to a row (Dashboard, Projects, Clients).
class MetricGrid extends StatelessWidget {
  const MetricGrid({super.key, required this.items, this.roundTile = false});

  final List<Metric> items;

  /// Circle icon tiles (Projects, Clients) instead of the Dashboard's rounded squares.
  final bool roundTile;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpace.md,
      children: [
        for (var i = 0; i < items.length; i += 2)
          // Both cards of a row are as high as the one with the longer label.
          IntrinsicHeight(
            child: Row(
              spacing: AppSpace.md,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _MetricCard(item: items[i], roundTile: roundTile),
                ),
                Expanded(
                  child: i + 1 < items.length
                      ? _MetricCard(item: items[i + 1], roundTile: roundTile)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.item, required this.roundTile});

  final Metric item;
  final bool roundTile;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tile = switch (item.tone) {
      MetricTone.neutral => palette.tileNeutral,
      MetricTone.warm => palette.tileWarm,
      MetricTone.amber => palette.tileAmber,
    };
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: tile,
              borderRadius: BorderRadius.circular(
                roundTile ? AppRadius.pill : AppRadius.tile,
              ),
            ),
            child: Icon(item.icon, size: 24, color: palette.foreground),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.label,
                  // Long labels (the client portal's) wrap to a second line.
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.label.copyWith(
                    color: palette.mutedForeground,
                  ),
                ),
                Text(
                  item.value,
                  style: AppTextStyles.metricValue.copyWith(
                    color: palette.foreground,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
