import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/my_calendar/day_task_list.dart';
import 'package:dayflow/features/my_calendar/calendar_client_filter.dart';
import 'package:dayflow/features/my_calendar/month_banner.dart';
import 'package:dayflow/features/my_calendar/month_calendar_grid.dart';
import 'package:dayflow/features/my_calendar/task_queries.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page_scaffold.dart';
import 'package:dayflow/widgets/two_columns.dart';

/// My Calendar: the user's tasks and their projects' client tasks and meetings,
/// as a month and then the selected day (today first). Filters by client.
class MyCalendarScreen extends StatefulWidget {
  const MyCalendarScreen({super.key});

  @override
  State<MyCalendarScreen> createState() => _MyCalendarScreenState();
}

class _MyCalendarScreenState extends State<MyCalendarScreen> {
  final _activities = Query(getAllActivities);
  DateTime _selected = DateFormatters.dayOf(DateTime.now());
  late DateTime _month = DateTime(_selected.year, _selected.month);
  bool _isSearching = false;
  String _search = '';
  String? _clientId;

  @override
  void initState() {
    super.initState();
    _activities.load();
  }

  @override
  void dispose() {
    _activities.dispose();
    super.dispose();
  }

  void _changeMonth(int by) =>
      setState(() => _month = DateTime(_month.year, _month.month + by));

  /// Hiding the field also clears what was typed in it.
  void _toggleSearch() => setState(() {
    _isSearching = !_isSearching;
    _search = '';
  });

  bool _isShown(String? id) => _clientId == null || id == _clientId;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final tasks = data.tasks;
    // What is for the chosen client, or everything
    List<Task> shownTasks() => [
      for (final task in tasks.data!)
        if (_isShown(task.clientId)) task,
    ];
    List<ClientActivity> shownActivities() => [
      for (final activity in _activities.data!)
        if (_isShown(activity.clientId)) activity,
    ];
    return PageScaffold(
      onRefresh: () =>
          Future.wait([tasks.load(), _activities.load(), data.clients.load()]),
      banner: MonthBanner(month: _month, onMove: _changeMonth),
      actions: [
        CalendarClientFilter(
          clients: data.clients,
          clientId: _clientId,
          onChanged: (clientId) => setState(() => _clientId = clientId),
        ),
        AppIconButton(
          icon: Icons.search_rounded,
          label: 'Search tasks',
          onPressed: _toggleSearch,
        ),
      ],
      children: [
        LoadView(
          queries: [tasks, _activities],
          builder: (context) => TwoColumns(
            left: AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpace.sm,
                vertical: AppSpace.md,
              ),
              child: MonthCalendarGrid(
                month: _month,
                selected: _selected,
                statuses: statusesByDay(shownTasks(), shownActivities()),
                onSelect: (date) => setState(() => _selected = date),
              ),
            ),
            right: DayTaskList(
              day: _selected,
              tasks: tasksOn(shownTasks(), _selected, search: _search),
              activities: activitiesOn(shownActivities(), _selected),
              onActivityChanged: _activities.load,
              onSearch: _isSearching
                  ? (text) => setState(() => _search = text)
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
