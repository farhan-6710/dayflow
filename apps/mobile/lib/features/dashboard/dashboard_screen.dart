import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/dashboard_header.dart';
import 'package:dayflow/features/dashboard/dashboard_stats.dart';
import 'package:dayflow/features/dashboard/notification_bell.dart';
import 'package:dayflow/features/dashboard/stat_list_card.dart';
import 'package:dayflow/features/dashboard/task_completion_card.dart';
import 'package:dayflow/features/dashboard/time_tracker_card.dart';
import 'package:dayflow/features/dashboard/todo_list_card.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/metric_grid.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// Home: greeting, metrics, the completion chart and the summary cards.
/// Everything is counted from the tasks, projects and client activities, so
/// it follows every edit.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final now = DateTime.now();
    return ListenableBuilder(
      listenable: Listenable.merge([
        data.tasks,
        data.projects,
        data.activities,
        data.account.profile,
      ]),
      builder: (context, _) {
        final tasks = data.tasks.value;
        return PageScaffold(
          center: Image.asset(
            AppAssets.logoFor(Theme.of(context).brightness),
            height: 34,
            semanticLabel: BrandManifest.name,
          ),
          actions: [const NotificationBell()],
          children: [
            DashboardHeader(name: data.account.profile.value.name, now: now),
            const SizedBox(height: AppSpace.md),
            MetricGrid(
              items: dashboardMetrics(tasks, data.projects.value, now),
            ),
            const SizedBox(height: AppSpace.lg),
            TaskCompletionCard(tasks: tasks),
            const SizedBox(height: AppSpace.lg),
            const TodoListCard(),
            const SizedBox(height: AppSpace.lg),
            StatListCard(
              title: 'Weekly insights',
              rows: weeklyInsights(tasks, now),
            ),
            const SizedBox(height: AppSpace.lg),
            StatListCard(
              title: 'Activity snapshot',
              rows: activitySnapshot(data.activities.value),
            ),
            const SizedBox(height: AppSpace.lg),
            const TimeTrackerCard(),
          ],
        );
      },
    );
  }
}
