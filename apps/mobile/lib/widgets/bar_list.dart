import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_section_header.dart';

/// One bar: its label, count and colour.
typedef BarItem = ({String label, int value, Color color});

/// A titled card of horizontal bars, each with its label and number, so it
/// reads without colour. Used for the analytics charts of both portals.
class BarList extends StatelessWidget {
  const BarList({
    super.key,
    required this.title,
    required this.bars,
    required this.emptyTitle,
    required this.emptyMessage,
  });

  final String title;
  final List<BarItem> bars;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final most = bars.fold(0, (top, bar) => bar.value > top ? bar.value : top);
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.md,
        children: [
          AppSectionHeader(title: title),
          if (most == 0)
            AppEmptyState(
              icon: Icons.bar_chart_rounded,
              title: emptyTitle,
              message: emptyMessage,
            ),
          if (most > 0)
            for (final bar in bars)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpace.xs,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          bar.label,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.label.copyWith(
                            color: palette.foreground,
                          ),
                        ),
                      ),
                      Text(
                        '${bar.value}',
                        style: AppTextStyles.body.copyWith(
                          color: palette.foreground,
                        ),
                      ),
                    ],
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: LinearProgressIndicator(
                      value: bar.value / most,
                      minHeight: 10,
                      color: bar.color,
                      backgroundColor: palette.secondary,
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}
