import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/client_portal/portal_project_row.dart';
import 'package:dayflow/features/client_portal/portal_scope.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/metric.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/metric_grid.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// The client's home: greeting, progress on their work, and each project's
/// open and finished activities.
class PortalDashboardScreen extends StatelessWidget {
  const PortalDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final palette = context.palette;
    return ListenableBuilder(
      listenable: Listenable.merge([
        data.projects,
        data.activities,
        data.account.profile,
      ]),
      builder: (context, _) {
        final projects = PortalScope.projects(data);
        final activities = PortalScope.activities(data);
        String done(ActivityKind kind) {
          final progress = PortalScope.progress(activities, kind);
          return '${progress.done}/${progress.total}';
        }

        return PageScaffold(
          title: 'Dashboard',
          children: [
            Text(
              'Hello, ${data.account.profile.value.name}',
              style: AppTextStyles.greeting.copyWith(color: palette.foreground),
            ),
            Text(
              'Projects and activities for '
              '${data.clientName(PortalScope.clientId)}.',
              style: AppTextStyles.body.copyWith(
                color: palette.mutedForeground,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            MetricGrid(
              items: [
                Metric(
                  label: 'Active projects',
                  value: '${projects.where((p) => p.isActive).length}',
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
                  label: 'Calls attended',
                  value: done(ActivityKind.call),
                  icon: Icons.phone_outlined,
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
                  for (final project in projects) ...[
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
          ],
        );
      },
    );
  }

  static String _openAndDone(List<ClientActivity> activities, String id) {
    final mine = activities.where((activity) => activity.projectId == id);
    final open = mine.where((activity) => activity.status.isOpen).length;
    return '$open open · ${mine.length - open} done';
  }
}
