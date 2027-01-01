import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/dashboard/recent_projects.dart';
import 'package:dayflow/features/dashboard/reminders_card.dart';
import 'package:dayflow/features/dashboard/tasks_card.dart';
import 'package:dayflow/features/dashboard/todos_card.dart';
import 'package:dayflow/features/reminders/alerts_hint.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page/two_columns.dart';
import 'package:material_ui/material_ui.dart';

/// The cards under the banner: tasks, to-do list, recent projects, reminders.
class HomeCards extends StatelessWidget {
  const HomeCards({super.key, required this.onOpenTab});

  final ValueChanged<AppTab> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return Column(
      children: [
        const AlertsHint(),
        LoadView(
          queries: [data.homeTasks, data.todos, data.projects, data.reminders],
          builder: (context) => TwoColumns(
            left: Column(
              spacing: AppSpace.lg,
              children: [
                TasksCard(
                  tasks: data.homeTasks.data!,
                  onOpenCalendar: () => onOpenTab(AppTab.calendar),
                ),
                TodosCard(todos: data.todos.data!),
              ],
            ),
            right: Column(
              spacing: AppSpace.lg,
              children: [
                RecentProjects(
                  projects: data.projects.data!,
                  onOpenAll: () => onOpenTab(AppTab.projects),
                ),
                RemindersCard(
                  reminders: data.reminders.data!,
                  onOpenAll: () => onOpenTab(AppTab.reminders),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
