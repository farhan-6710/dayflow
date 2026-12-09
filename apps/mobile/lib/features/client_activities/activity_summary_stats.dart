import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_activities/activity_meta.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/metric.dart';
import 'package:dayflow/widgets/metric_grid.dart';

/// Open tasks, completed tasks, meetings and calls, for a project or client.
class ActivitySummaryStats extends StatelessWidget {
  const ActivitySummaryStats({super.key, required this.activities});

  final List<ClientActivity> activities;

  @override
  Widget build(BuildContext context) {
    final totals = activityTotals(activities);
    return MetricGrid(
      roundTile: true,
      items: [
        Metric(
          label: 'Open Tasks',
          value: '${totals.openTasks}',
          icon: Icons.checklist_rounded,
        ),
        Metric(
          label: 'Completed',
          value: '${totals.doneTasks}',
          icon: Icons.check_circle_outline_rounded,
        ),
        Metric(
          label: 'Meetings',
          value: '${totals.meetings}',
          icon: Icons.event_outlined,
        ),
        Metric(
          label: 'Calls',
          value: '${totals.calls}',
          icon: Icons.phone_outlined,
        ),
      ],
    );
  }
}
