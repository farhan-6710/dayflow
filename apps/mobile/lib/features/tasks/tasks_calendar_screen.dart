import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/tasks/calendar_header.dart';
import 'package:dayflow/features/tasks/day_task_list.dart';
import 'package:dayflow/features/tasks/month_calendar_grid.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_search_field.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// A month grid, then the selected day's tasks. Opens on today.
class TasksCalendarScreen extends StatefulWidget {
  const TasksCalendarScreen({super.key});

  @override
  State<TasksCalendarScreen> createState() => _TasksCalendarScreenState();
}

class _TasksCalendarScreenState extends State<TasksCalendarScreen> {
  DateTime _selected = DateFormatters.dayOf(DateTime.now());
  late DateTime _month = DateTime(_selected.year, _selected.month);
  bool _searching = false;
  String _query = '';

  void _changeMonth(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  Future<void> _add() async {
    final store = AppDataScope.of(context).tasks;
    final task = await showFormSheet<Task>(
      context,
      title: 'New task',
      form: TaskForm(day: _selected),
    );
    if (task == null || !mounted) return;
    store.add(task);
    showAppToast(context, 'Task added');
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AppDataScope.of(context).tasks,
      builder: (context, tasks, _) => PageScaffold(
        title: 'Tasks Calendar',
        actions: [
          AppIconButton(
            icon: Icons.search_rounded,
            label: 'Search tasks',
            // Hiding the field also clears what was typed in it.
            onPressed: () => setState(() {
              _searching = !_searching;
              _query = '';
            }),
          ),
          AppAddButton(label: 'Add task', onPressed: _add),
        ],
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Column(
              children: [
                CalendarHeader(
                  title: DateFormatters.monthYear(_month),
                  onPrevious: () => _changeMonth(-1),
                  onNext: () => _changeMonth(1),
                ),
                const SizedBox(height: AppSpace.md),
                MonthCalendarGrid(
                  month: _month,
                  selected: _selected,
                  statuses: statusesByDay(tasks),
                  onSelect: (date) => setState(() => _selected = date),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          if (_searching)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.md),
              child: AppSearchField(
                hint: "Search this day's tasks...",
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
          DayTaskList(
            day: _selected,
            tasks: tasksOn(tasks, _selected, query: _query),
          ),
        ],
      ),
    );
  }
}
