import 'package:dayflow/features/dashboard/home_task_row.dart';
import 'package:dayflow/features/dashboard/tasks_empty.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/models/home_tasks.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/cards/section_empty.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/tabs/tab_fade_in.dart';
import 'package:dayflow/widgets/tabs/underline_tabs.dart';
import 'package:material_ui/material_ui.dart';

/// The open tasks: today's, the overdue and the upcoming ones, as tabs.
class TasksCard extends StatefulWidget {
  const TasksCard({
    super.key,
    required this.tasks,
    required this.onOpenCalendar,
  });

  final HomeTasks tasks;
  final VoidCallback onOpenCalendar;

  @override
  State<TasksCard> createState() => _TasksCardState();
}

class _TasksCardState extends State<TasksCard> {
  /// The most rows a tab shows. My Calendar has the rest.
  static const _maxRows = 4;
  static const _today = 0;
  int _tab = _today;

  void _add() => showFormSheet(
    context,
    title: 'New task',
    form: TaskForm(day: DateUtils.dateOnly(DateTime.now())),
  );

  static String _day(Task task) => DateFormatters.monthDay(task.date!);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final all = tasksOn(widget.tasks.today, now);
    final today = all.where((task) => task.status.isOpen).toList();
    final done = all.where((task) => task.status == TaskStatus.done).length;
    final HomeTasks(:overdue, :upcoming) = widget.tasks;
    final tasks = [today, overdue, byDayAndStart(upcoming)][_tab];
    final counts = [
      today.length,
      widget.tasks.totalOverdue,
      widget.tasks.totalUpcoming,
    ];
    if (today.isEmpty && overdue.isEmpty && upcoming.isEmpty) {
      return TasksEmpty(
        isFirst: widget.tasks.total == 0,
        isAllDone: all.isNotEmpty,
        onAdd: _add,
        onOpenCalendar: widget.onOpenCalendar,
      );
    }
    final hasMore = counts[_tab] > _maxRows;
    final empty = [
      all.isEmpty ? 'Nothing planned for today.' : 'All done for today.',
      'Nothing is overdue.',
      'Nothing planned after today.',
    ][_tab];
    return SectionCard(
      title: 'Tasks',
      summary: all.isEmpty
          ? 'No tasks today'
          : '$done of ${all.length} done today',
      trailing: AppAddButton(label: 'New task', onPressed: _add),
      footer: hasMore
          ? 'To see all ${counts[_tab]} tasks, visit My Calendar'
          : 'Open My Calendar',
      onFooter: widget.onOpenCalendar,
      children: [
        const Divider(),
        UnderlineTabs(
          labels: [
            'Today (${counts[0]})',
            'Overdue (${counts[1]})',
            'Upcoming (${counts[2]})',
          ],
          selected: _tab,
          onSelect: (tab) => setState(() => _tab = tab),
        ),
        TabFadeIn(
          tab: _tab,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (tasks.isEmpty) SectionEmpty(empty),
              for (final task in tasks.take(_maxRows))
                HomeTaskRow(
                  key: ValueKey(task.id),
                  task: task,
                  when: _tab == _today ? task.start ?? 'No time' : _day(task),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
