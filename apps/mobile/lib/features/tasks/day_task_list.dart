import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/features/tasks/task_list_item.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_search_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/section_card.dart';
import 'package:dayflow/widgets/section_empty.dart';

/// The card of the selected day: how much is done, and its tasks.
class DayTaskList extends StatelessWidget {
  const DayTaskList({
    super.key,
    required this.day,
    required this.tasks,
    required this.onSearch,
    this.clientId,
  });

  final DateTime day;
  final List<Task> tasks;

  /// Null hides the search field.
  final ValueChanged<String>? onSearch;

  /// The client the calendar is filtered by, for a new task.
  final String? clientId;

  @override
  Widget build(BuildContext context) {
    final onSearch = this.onSearch;
    final done = tasks.where((task) => task.status == TaskStatus.done).length;
    final isToday = DateFormatters.sameDay(day, DateTime.now());
    return SectionCard(
      title: isToday ? 'Today' : DateFormatters.longDay(day),
      summary: tasks.isEmpty ? 'No tasks' : '$done of ${tasks.length} done',
      trailing: AppAddButton(
        label: 'Add task',
        onPressed: () => showFormSheet(
          context,
          title: 'New task',
          form: TaskForm(day: day, clientId: clientId),
        ),
      ),
      children: [
        if (onSearch != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              0,
              AppSpace.lg,
              AppSpace.md,
            ),
            child: AppSearchField(
              hint: "Search this day's tasks...",
              onChanged: onSearch,
            ),
          ),
        const Divider(),
        if (tasks.isEmpty)
          SectionEmpty(
            onSearch == null
                ? 'Nothing is planned for this day.'
                : 'Nothing matches on this day.',
          ),
        for (final (index, task) in tasks.indexed) ...[
          if (index > 0) const Divider(),
          TaskListItem(key: ValueKey(task.id), task: task),
        ],
      ],
    );
  }
}
