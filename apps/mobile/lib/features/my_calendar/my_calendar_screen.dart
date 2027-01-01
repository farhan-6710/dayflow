import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/assistant/assistant_button.dart';
import 'package:dayflow/features/my_calendar/calendar_client_filter.dart';
import 'package:dayflow/features/my_calendar/calendar_month.dart';
import 'package:dayflow/features/my_calendar/day_task_list.dart';
import 'package:dayflow/features/my_calendar/month_banner.dart';
import 'package:dayflow/features/my_calendar/month_calendar_grid.dart';
import 'package:dayflow/features/tasks/task_order.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/cards/app_card.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page/page_scaffold.dart';
import 'package:dayflow/widgets/page/two_columns.dart';
import 'package:material_ui/material_ui.dart';

/// My Calendar: the user's tasks and their projects' client tasks and meetings,
/// as a month and then the selected day (today first). Filters by client.
class MyCalendarScreen extends StatefulWidget {
  const MyCalendarScreen({super.key});

  @override
  State<MyCalendarScreen> createState() => _MyCalendarScreenState();
}

class _MyCalendarScreenState extends State<MyCalendarScreen> {
  late final _data = AppDataScope.of(context);

  /// The month before stays on the screen while a new one loads.
  late final _loaded = Query(() => getCalendarMonth(_month, _selected));
  DateTime _selected = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_selected.year, _selected.month);
  bool _isSearching = false;
  String _search = '';
  String? _clientId;

  @override
  void initState() {
    super.initState();
    _data.taskQueries.add(_loaded);
    _loaded.load();
  }

  @override
  void dispose() {
    _data.taskQueries.remove(_loaded);
    _loaded.dispose();
    super.dispose();
  }

  void _changeMonth(int by) {
    setState(() => _month = DateTime(_month.year, _month.month + by));
    _loaded.load();
  }

  /// Hiding the field also clears what was typed in it.
  void _toggleSearch() => setState(() {
    _isSearching = !_isSearching;
    _search = '';
  });

  @override
  Widget build(BuildContext context) => PageScaffold(
    onRefresh: () => Future.wait([_loaded.load(), _data.clients.load()]),
    banner: MonthBanner(month: _month, loaded: _loaded, onMove: _changeMonth),
    actions: [
      CalendarClientFilter(
        clients: _data.clients,
        clientId: _clientId,
        onChanged: (clientId) => setState(() => _clientId = clientId),
      ),
      AppIconButton(
        icon: Icons.search_rounded,
        label: 'Search tasks',
        onPressed: _toggleSearch,
      ),
      const AssistantButton(),
    ],
    children: [
      LoadView(queries: [_loaded], builder: (context) => _content()),
    ],
  );

  /// The month, then the selected day.
  Widget _content() {
    final shown = _loaded.data!.forClient(_clientId);
    return TwoColumns(
      left: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.md,
        ),
        child: MonthCalendarGrid(
          month: _month,
          selected: _selected,
          statuses: statusesByDay(shown.tasks, shown.activities),
          onSelect: (date) => setState(() => _selected = date),
        ),
      ),
      right: DayTaskList(
        day: _selected,
        isLoaded: shown.hasDay(_selected),
        tasks: tasksOn(shown.tasks, _selected, search: _search),
        activities: activitiesOn(shown.activities, _selected),
        onActivityChanged: _loaded.load,
        onSearch: _isSearching
            ? (text) => setState(() => _search = text)
            : null,
      ),
    );
  }
}
