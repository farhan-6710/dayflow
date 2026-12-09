import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/client_portal/portal_scope.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/metric.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/bar_list.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';
import 'package:dayflow/widgets/metric_grid.dart';
import 'package:dayflow/widgets/status_colors.dart';

/// How the work on the client's projects is moving.
class PortalAnalyticsScreen extends StatelessWidget {
  const PortalAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final palette = context.palette;
    return ListenableBuilder(
      listenable: Listenable.merge([data.projects, data.activities]),
      builder: (context, _) {
        final activities = PortalScope.activities(data);
        final open = activities.where((a) => a.status.isOpen).length;
        final done = activities.length - open;
        final rate = activities.isEmpty
            ? 0
            : (done * 100 / activities.length).round();
        return DetailScaffold(
          title: 'Analytics',
          children: [
            MetricGrid(
              items: [
                Metric(
                  label: 'All activities',
                  value: '${activities.length}',
                  icon: Icons.layers_outlined,
                ),
                Metric(
                  label: 'Open',
                  value: '$open',
                  icon: Icons.hourglass_empty_rounded,
                  tone: MetricTone.warm,
                ),
                Metric(
                  label: 'Completed',
                  value: '$done',
                  icon: Icons.check_circle_outline_rounded,
                  tone: MetricTone.amber,
                ),
                Metric(
                  label: 'Completion rate',
                  value: '$rate%',
                  icon: Icons.pie_chart_outline_rounded,
                ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            BarList(
              title: 'Activities by status',
              emptyTitle: 'No activities yet',
              emptyMessage: 'Tasks, meetings and calls show here.',
              bars: [
                for (final status in ActivityStatus.values)
                  (
                    label: status.label,
                    value: activities.where((a) => a.status == status).length,
                    color: activityStatusColor(status, palette),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            BarList(
              title: 'By project',
              emptyTitle: 'No activities yet',
              emptyMessage: 'Each shared project is counted here.',
              bars: [
                for (final project in PortalScope.projects(data))
                  (
                    label: project.name,
                    value: activities
                        .where((a) => a.projectId == project.id)
                        .length,
                    color: project.color,
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
