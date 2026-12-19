import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/dashboard/home_card.dart';
import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/features/dashboard/home_task_row.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/underline_tabs.dart';

/// The open tasks: today's, the overdue and the upcoming ones, as tabs.
class TasksCard extends StatefulWidget {
  const TasksCard({
    super.key,
    required this.tasks,
    required this.onOpenCalendar,
  });

  final List<Task> tasks;
  final VoidCallback onOpenCalendar;

  @override
  State<TasksCard> createState() => _TasksCardState();
}

class _TasksCardState extends State<TasksCard> {
  /// How many rows show until the user asks for all.
  static const _maxRows = 4;
  static const _today = 0;
  int _tab = _today;
  bool _showAll = false;

  static String _day(Task task) => DateFormatters.monthDay(task.date!);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final now = DateTime.now();
    final all = tasksOn(widget.tasks, now);
    final today = all.where((task) => task.status.isOpen).toList();
    final done = all.where((task) => task.status == TaskStatus.done).length;
    final overdue = overdueTasks(widget.tasks, now);
    final upcoming = upcomingTasks(widget.tasks, now);
    final tasks = [today, overdue, upcoming][_tab];
    final hasMore = tasks.length > _maxRows && !_showAll;
    final empty = [
      all.isEmpty ? 'Nothing planned for today.' : 'All done for today.',
      'Nothing is overdue.',
      'Nothing planned after today.',
    ][_tab];
    return HomeCard(
      title: 'Tasks',
      summary: all.isEmpty
          ? 'No tasks today'
          : '$done of ${all.length} done today',
      addLabel: 'New task',
      onAdd: () => showFormSheet(
        context,
        title: 'New task',
        form: TaskForm(day: DateFormatters.dayOf(now)),
      ),
      footer: hasMore ? 'Show all ${tasks.length}' : 'Open calendar',
      onFooter: hasMore
          ? () => setState(() => _showAll = true)
          : widget.onOpenCalendar,
      children: [
        if (all.isNotEmpty)
          LinearProgressIndicator(
            value: done / all.length,
            minHeight: 3,
            color: palette.chartAccent,
            backgroundColor: palette.secondary,
            semanticsLabel: 'Tasks done today',
          ),
        UnderlineTabs(
          labels: [
            'Today (${today.length})',
            'Overdue (${overdue.length})',
            'Upcoming (${upcoming.length})',
          ],
          selected: _tab,
          onSelect: (tab) => setState(() {
            _tab = tab;
            _showAll = false;
          }),
        ),
        if (tasks.isEmpty) HomeCardEmpty(empty),
        for (final task in hasMore ? tasks.take(_maxRows) : tasks)
          HomeTaskRow(
            key: ValueKey(task.id),
            task: task,
            when: _tab == _today ? task.start ?? 'No time' : _day(task),
          ),
      ],
    );
  }
}
