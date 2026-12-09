import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/features/dashboard/completion_chart.dart';
import 'package:dayflow/features/dashboard/completion_data.dart';
import 'package:dayflow/features/dashboard/completion_legend.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// The chart card. Its picker chooses this month or one of the two before,
/// and the chart compares that month with the month before it.
class TaskCompletionCard extends StatefulWidget {
  const TaskCompletionCard({super.key, required this.tasks});

  final List<Task> tasks;

  @override
  State<TaskCompletionCard> createState() => _TaskCompletionCardState();
}

class _TaskCompletionCardState extends State<TaskCompletionCard> {
  static final _now = DateTime.now();
  static final _months = [
    for (var back = 0; back < 3; back++) DateTime(_now.year, _now.month - back),
  ];

  DateTime _month = _months.first;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final data = CompletionData.fromTasks(widget.tasks, _month, _now);
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        children: [
          AppSectionHeader(
            title: 'Task completion',
            trailing: PopupMenuButton<DateTime>(
              tooltip: 'Choose month',
              onSelected: (month) => setState(() => _month = month),
              itemBuilder: (_) => [
                for (final month in _months)
                  PopupMenuItem(
                    value: month,
                    child: Text(DateFormatters.shortMonthYear(month)),
                  ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: palette.border),
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpace.xs,
                  children: [
                    Text(
                      DateFormatters.shortMonthYear(_month),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: palette.foreground,
                      ),
                    ),
                    Icon(
                      Icons.expand_more_rounded,
                      size: 18,
                      color: palette.foreground,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          CompletionChart(data: data),
          const SizedBox(height: AppSpace.lg),
          CompletionLegend(data: data),
        ],
      ),
    );
  }
}
