import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/tasks/calendar_header.dart';
import 'package:dayflow/features/tasks/day_task_list.dart';
import 'package:dayflow/features/tasks/month_calendar_grid.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_search_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page_scaffold.dart';
import 'package:dayflow/widgets/two_columns.dart';

/// Tasks: a month grid, then the tasks of the selected day. Opens on today.
class TasksCalendarScreen extends StatefulWidget {
  const TasksCalendarScreen({super.key});

  @override
  State<TasksCalendarScreen> createState() => _TasksCalendarScreenState();
}

class _TasksCalendarScreenState extends State<TasksCalendarScreen> {
  DateTime _selected = DateFormatters.dayOf(DateTime.now());
  late DateTime _month = DateTime(_selected.year, _selected.month);
  bool _isSearching = false;
  String _search = '';

  void _changeMonth(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  /// Hiding the field also clears what was typed in it.
  void _toggleSearch() => setState(() {
    _isSearching = !_isSearching;
    _search = '';
  });

  @override
  Widget build(BuildContext context) {
    final tasks = AppDataScope.of(context).tasks;
    return PageScaffold(
      onRefresh: tasks.load,
      actions: [
        AppIconButton(
          icon: Icons.search_rounded,
          label: 'Search tasks',
          onPressed: _toggleSearch,
        ),
        AppAddButton(
          label: 'Add task',
          onPressed: () => showFormSheet(
            context,
            title: 'New task',
            form: TaskForm(day: _selected),
          ),
        ),
      ],
      children: [
        LoadView(
          queries: [tasks],
          builder: (context) => TwoColumns(
            left: AppCard(
              padding: const EdgeInsets.all(AppSpace.md),
              child: Column(
                spacing: AppSpace.sm,
                children: [
                  CalendarHeader(
                    title: DateFormatters.monthYear(_month),
                    onPrevious: () => _changeMonth(-1),
                    onNext: () => _changeMonth(1),
                  ),
                  MonthCalendarGrid(
                    month: _month,
                    selected: _selected,
                    statuses: statusesByDay(tasks.data!),
                    onSelect: (date) => setState(() => _selected = date),
                  ),
                ],
              ),
            ),
            right: Column(
              spacing: AppSpace.md,
              children: [
                if (_isSearching)
                  AppSearchField(
                    hint: "Search this day's tasks...",
                    onChanged: (text) => setState(() => _search = text),
                  ),
                DayTaskList(
                  day: _selected,
                  tasks: tasksOn(tasks.data!, _selected, search: _search),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
