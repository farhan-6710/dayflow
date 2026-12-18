import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_activities/activity_meta.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/metric.dart';
import 'package:dayflow/widgets/metric_grid.dart';

/// Open and completed tasks and meetings, for a project or client.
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
          label: 'Completed Tasks',
          value: '${totals.doneTasks}',
          icon: Icons.check_circle_outline_rounded,
        ),
        Metric(
          label: 'Open Meetings',
          value: '${totals.openMeetings}',
          icon: Icons.event_outlined,
        ),
        Metric(
          label: 'Completed Meetings',
          value: '${totals.doneMeetings}',
          icon: Icons.event_available_outlined,
        ),
      ],
    );
  }
}
