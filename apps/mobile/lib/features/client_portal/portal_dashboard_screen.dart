import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/client_portal/portal_gate.dart';
import 'package:dayflow/features/client_portal/portal_project_row.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/metric.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/metric_grid.dart';

/// The client's home: greeting, progress on their work, and each project's
/// open and finished activities.
class PortalDashboardScreen extends StatelessWidget {
  const PortalDashboardScreen({super.key});

  static String _openAndDone(List<ClientActivity> activities, String id) {
    final mine = activities.where((activity) => activity.projectId == id);
    final open = mine.where((activity) => activity.status.isOpen).length;
    return '$open open · ${mine.length - open} done';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final name = AppDataScope.of(context).account.profile;
    return PortalGate(
      title: 'Dashboard',
      children: (context, portal) {
        final activities = portal.activities.value;
        final open = activities.where((a) => a.status.isOpen).length;
        String done(ActivityKind kind) {
          final ofKind = activities.where((a) => a.kind == kind);
          final finished = ofKind.where((a) => !a.status.isOpen).length;
          return '$finished/${ofKind.length}';
        }

        return [
          Text(
            'Hello, ${name.value.name}',
            style: AppTextStyles.greeting.copyWith(color: palette.foreground),
          ),
          Text(
            'Projects and activities shared with you.',
            style: AppTextStyles.body.copyWith(color: palette.mutedForeground),
          ),
          const SizedBox(height: AppSpace.lg),
          MetricGrid(
            items: [
              Metric(
                label: 'Active projects',
                value: '${portal.projects.value.length}',
                icon: Icons.folder_outlined,
              ),
              Metric(
                label: 'Tasks completed',
                value: done(ActivityKind.task),
                icon: Icons.check_circle_outline_rounded,
                tone: MetricTone.amber,
              ),
              Metric(
                label: 'Meetings completed',
                value: done(ActivityKind.meeting),
                icon: Icons.event_outlined,
              ),
              Metric(
                label: 'Still open',
                value: '$open',
                icon: Icons.hourglass_empty_rounded,
                tone: MetricTone.warm,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.all(AppSpace.lg),
                  child: AppSectionHeader(title: 'Project activity'),
                ),
                for (final project in portal.projects.value) ...[
                  const Divider(),
                  PortalProjectRow(
                    key: ValueKey(project.id),
                    project: project,
                    detail: _openAndDone(activities, project.id),
                  ),
                ],
              ],
            ),
          ),
        ];
      },
    );
  }
}
