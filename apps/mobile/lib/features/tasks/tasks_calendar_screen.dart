import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/tasks/calendar_header.dart';
import 'package:dayflow/features/tasks/day_task_list.dart';
import 'package:dayflow/features/tasks/month_calendar_grid.dart';
import 'package:dayflow/features/tasks/task_actions.dart';
import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_search_field.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// A month grid, then the selected day's tasks, from Supabase. Opens on
/// today; pull down to reload.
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

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context).tasks;
    return ListenableBuilder(
      listenable: Listenable.merge([data.items, data.loading, data.error]),
      builder: (context, _) => PageScaffold(
        title: 'Tasks Calendar',
        onRefresh: data.load,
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
          AppAddButton(
            label: 'Add task',
            onPressed: () => TaskActions.add(context, _selected),
          ),
        ],
        children: [
          if (data.error.value case final error?)
            AppEmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Tasks did not load',
              message: error,
            ),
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
                  statuses: statusesByDay(data.items.value),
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
          if (data.loading.value && data.items.value.isEmpty)
            const Center(child: CircularProgressIndicator())
          else
            DayTaskList(
              day: _selected,
              tasks: tasksOn(data.items.value, _selected, query: _query),
            ),
        ],
      ),
    );
  }
}
