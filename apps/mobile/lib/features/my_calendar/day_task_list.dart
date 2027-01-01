import 'package:dayflow/features/client_activities/activity_row.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/features/tasks/task_list_item.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/cards/section_empty.dart';
import 'package:dayflow/widgets/forms/app_search_field.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// The card of the selected day: how much is done, its tasks, then its client
/// tasks and meetings, which can be changed here too.
class DayTaskList extends StatelessWidget {
  const DayTaskList({
    super.key,
    required this.day,
    required this.isLoaded,
    required this.tasks,
    required this.activities,
    required this.onActivityChanged,
    required this.onSearch,
  });

  final DateTime day;

  /// False while the day's month is loading, or when that failed.
  final bool isLoaded;
  final List<Task> tasks;
  final List<ClientActivity> activities;

  /// Loads the month again.
  final Future<void> Function() onActivityChanged;

  /// Null hides the search field.
  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    final onSearch = this.onSearch;
    final done =
        tasks.where((task) => task.status == TaskStatus.done).length +
        activities.where((activity) => !activity.isOpen).length;
    final total = tasks.length + activities.length;
    final isToday = DateUtils.isSameDay(day, DateTime.now());
    var summary = total == 0 ? 'Nothing planned' : '$done of $total done';
    if (!isLoaded) summary = '';
    return SectionCard(
      title: isToday ? 'Today' : DateFormatters.longDay(day),
      summary: summary,
      trailing: AppAddButton(
        label: 'Add task',
        onPressed: () => showFormSheet(
          context,
          title: 'New task',
          form: TaskForm(day: day),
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
        if (!isLoaded) const SectionEmpty('This day has not loaded yet.'),
        if (isLoaded && total == 0)
          SectionEmpty(
            onSearch == null
                ? 'Nothing is planned for this day.'
                : 'Nothing matches on this day.',
          ),
        for (final (index, task) in tasks.indexed) ...[
          if (index > 0) const Divider(),
          TaskListItem(key: ValueKey(task.id), task: task),
        ],
        for (final (index, activity) in activities.indexed) ...[
          if (index > 0 || tasks.isNotEmpty) const Divider(),
          ActivityRow(
            key: ValueKey(activity.id),
            side: AppPortal.workspace,
            activity: activity,
            canEdit: true,
            onChanged: onActivityChanged,
          ),
        ],
      ],
    );
  }
}
