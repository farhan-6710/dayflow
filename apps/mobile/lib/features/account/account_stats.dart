import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/demo_client.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/metric.dart';
import 'package:dayflow/models/portal.dart';

/// Account totals: pending tasks, projects and reminders for the owner;
/// shared projects and open and finished activities for a client.
List<Metric> accountStats(AppData data, Portal portal) {
  if (portal == Portal.client) {
    final projectIds = {
      for (final project in data.projects.value)
        if (project.clientId == DemoClient.id) project.id,
    };
    final activities = data.activities.value.where(
      (activity) => projectIds.contains(activity.projectId),
    );
    final open = activities.where((activity) => activity.status.isOpen);
    return [
      Metric(
        label: 'Projects',
        value: '${projectIds.length}',
        icon: Icons.folder_outlined,
      ),
      Metric(
        label: 'Open activities',
        value: '${open.length}',
        icon: Icons.hourglass_empty_rounded,
      ),
      Metric(
        label: 'Completed',
        value: '${activities.length - open.length}',
        icon: Icons.check_circle_outline_rounded,
      ),
    ];
  }
  final pending = data.tasks.items.value.where((task) => task.status.isOpen);
  return [
    Metric(
      label: 'Pending tasks',
      value: '${pending.length}',
      icon: Icons.hourglass_empty_rounded,
    ),
    Metric(
      label: 'Projects',
      value: '${data.projects.value.length}',
      icon: Icons.folder_outlined,
    ),
    Metric(
      label: 'Reminders',
      value: '${data.reminders.items.value.length}',
      icon: Icons.event_repeat_outlined,
    ),
  ];
}
