import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/tasks/task_list_item.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_empty_state.dart';

/// The selected day with its number of tasks, then the task cards.
class DayTaskList extends StatelessWidget {
  const DayTaskList({super.key, required this.day, required this.tasks});

  final DateTime day;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      spacing: AppSpace.md,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormatters.fullDay(day),
                style: AppTextStyles.sectionTitle.copyWith(
                  color: palette.foreground,
                ),
              ),
            ),
            Text(
              '${tasks.length} ${tasks.length == 1 ? 'task' : 'tasks'}',
              style: AppTextStyles.bodySmall.copyWith(
                color: palette.mutedForeground,
              ),
            ),
          ],
        ),
        if (tasks.isEmpty)
          const AppEmptyState(
            icon: Icons.event_available_outlined,
            title: 'No tasks',
            message: 'Nothing is planned for this day.',
          ),
        for (final task in tasks)
          TaskListItem(key: ValueKey(task.id), task: task),
      ],
    );
  }
}
