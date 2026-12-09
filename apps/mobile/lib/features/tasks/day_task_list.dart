import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/tasks/task_day_header.dart';
import 'package:dayflow/features/tasks/task_list_item.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_empty_state.dart';

/// The selected day's heading and its task cards, or an empty state.
class DayTaskList extends StatelessWidget {
  const DayTaskList({super.key, required this.day, required this.tasks});

  final DateTime day;
  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TaskDayHeader(title: DateFormatters.fullDay(day), count: tasks.length),
        const SizedBox(height: AppSpace.md),
        if (tasks.isEmpty)
          const AppEmptyState(
            icon: Icons.event_available_outlined,
            title: 'No tasks',
            message: 'Nothing is planned for this day.',
          ),
        for (final task in tasks)
          Padding(
            key: ValueKey(task.id),
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: TaskListItem(task: task),
          ),
      ],
    );
  }
}
