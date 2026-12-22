import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/my_calendar/task_form.dart';
import 'package:dayflow/features/my_calendar/task_list_item.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/section_card.dart';
import 'package:dayflow/widgets/section_empty.dart';

/// The tasks of one project, by day. With [projectId] it adds and changes
/// them; without it (the client portal) it only shows them.
class ProjectTasks extends StatelessWidget {
  const ProjectTasks({super.key, required this.tasks, this.projectId});

  final List<Task> tasks;
  final String? projectId;

  @override
  Widget build(BuildContext context) {
    final projectId = this.projectId;
    final open = tasks.where((task) => task.status.isOpen).length;
    return SectionCard(
      title: 'Tasks',
      summary: tasks.isEmpty ? 'No tasks yet' : '$open of ${tasks.length} open',
      trailing: projectId == null
          ? null
          : AppAddButton(
              label: 'Add task',
              onPressed: () => showFormSheet(
                context,
                title: 'New task',
                form: TaskForm(
                  day: DateFormatters.dayOf(DateTime.now()),
                  projectId: projectId,
                ),
              ),
            ),
      children: [
        const Divider(),
        if (tasks.isEmpty)
          SectionEmpty(
            projectId == null
                ? 'Tasks your freelancer plans appear here.'
                : 'Add a task for this project.',
          ),
        for (final (index, task) in tasks.indexed) ...[
          if (index > 0) const Divider(),
          TaskListItem(
            key: ValueKey(task.id),
            task: task,
            showDay: true,
            canEdit: projectId != null,
          ),
        ],
      ],
    );
  }
}
