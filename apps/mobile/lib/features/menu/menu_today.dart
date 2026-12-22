import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/up_next.dart';
import 'package:dayflow/features/my_calendar/task_queries.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// The day in the top of the menu: the date, how many of today's tasks are
/// done, and what is up next.
class MenuToday extends StatelessWidget {
  const MenuToday({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tasks = AppDataScope.of(context).tasks;
    final now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.sm,
      children: [
        ListenableBuilder(
          listenable: tasks,
          builder: (context, _) {
            final today = tasksOn(tasks.data ?? const [], now);
            final done = today.where((t) => t.status == TaskStatus.done).length;
            final summary = tasks.data == null
                ? ''
                : today.isEmpty
                ? 'No tasks today'
                : '$done of ${today.length} done';
            return Column(
              spacing: AppSpace.sm,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        DateFormatters.longDay(now),
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(
                          color: palette.foreground,
                        ),
                      ),
                    ),
                    Text(
                      summary,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: palette.mutedForeground,
                      ),
                    ),
                  ],
                ),
                // The line above says the same, so it is only for the eye
                ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: today.isEmpty ? 0 : done / today.length,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    backgroundColor: palette.foreground.withValues(alpha: 0.12),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpace.xs),
        UpNext(now: now),
      ],
    );
  }
}
