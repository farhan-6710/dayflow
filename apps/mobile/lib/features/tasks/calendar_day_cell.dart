import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/features/tasks/task_status_color.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_palette.dart';

/// One day: its number, then one dot per task (up to three), coloured by status.
class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({
    super.key,
    required this.day,
    required this.statuses,
    required this.selected,
    required this.inMonth,
    required this.onTap,
  });

  final int day;

  /// The day's task statuses, in time order.
  final List<TaskStatus> statuses;

  static const _maxDots = 3;
  final bool selected;
  final bool inMonth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final numberColor = selected
        ? palette.primaryForeground
        : inMonth
        ? palette.foreground
        : palette.mutedForeground;
    return Semantics(
      button: true,
      selected: selected,
      label: '$day, ${statuses.length} tasks',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: inMonth ? onTap : null,
        child: Container(
          height: 46,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: selected ? palette.insightUpBg : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 40,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? palette.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Text(
                  '$day',
                  style: AppTextStyles.body.copyWith(color: numberColor),
                ),
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 2,
                children: [
                  for (final status in statuses.take(_maxDots))
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: taskStatusColor(status, palette),
                        shape: BoxShape.circle,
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
