import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/app/menu_row.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/features/my_calendar/task_queries.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/soft_chip.dart';

/// The main pages, each with one line on what is going on there.
class MenuPages extends StatelessWidget {
  const MenuPages({super.key, required this.current, required this.onOpen});

  final AppTab current;
  final ValueChanged<AppTab> onOpen;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([data.tasks, data.projects, data.reminders]),
      builder: (context, _) {
        final now = DateTime.now();
        final overdue = overdueTasks(data.tasks.data ?? const [], now).length;
        return Column(
          spacing: AppSpace.xs,
          children: [
            for (final tab in AppTab.values)
              if (tab != AppTab.profile)
                MenuRow(
                  icon: tab.icon,
                  label: tab.label,
                  note: _note(tab, data, now),
                  isSelected: tab == current,
                  onTap: () => onOpen(tab),
                  trailing: tab == AppTab.calendar && overdue > 0
                      ? SoftChip('$overdue overdue')
                      : null,
                ),
          ],
        );
      },
    );
  }

  /// Null until the page's data has loaded.
  static String? _note(AppTab tab, AppData data, DateTime now) {
    switch (tab) {
      case AppTab.home:
        return 'Your day at a glance';
      case AppTab.calendar:
        final tasks = data.tasks.data;
        if (tasks == null) return null;
        final left = tasksOn(tasks, now).where((t) => t.status.isOpen).length;
        return left == 0 ? 'Nothing left today' : '$left left today';
      case AppTab.projects:
        final projects = data.projects.data;
        if (projects == null) return null;
        return '${projects.where((project) => project.isActive).length} active';
      case AppTab.reminders:
        final reminders = data.reminders.data;
        if (reminders == null) return null;
        final next = nextAlerts(reminders, now).firstOrNull;
        return next == null
            ? 'No alerts set'
            : 'Next: ${nextReminderTime(next.$1, now)}';
      case AppTab.profile:
        return null;
    }
  }
}
