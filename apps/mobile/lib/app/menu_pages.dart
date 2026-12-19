import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/app/menu_row.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/features/tasks/task_queries.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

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
                  trailing: tab == AppTab.tasks && overdue > 0
                      ? _Badge('$overdue overdue')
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
      case AppTab.tasks:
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

/// A small coral label for what needs attention.
class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: 2),
      decoration: BoxDecoration(
        color: palette.chartAccent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(color: palette.foreground),
      ),
    );
  }
}
