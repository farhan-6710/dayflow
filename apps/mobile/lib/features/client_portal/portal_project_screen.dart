import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/client_activities/activities_block.dart';
import 'package:dayflow/features/client_activities/activity_summary_stats.dart';
import 'package:dayflow/features/client_portal/portal_scope.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_status_chip.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';

/// One shared project in the portal: its status and activities. The client
/// can raise tasks, meetings and calls, and edit only the ones they raised.
class PortalProjectScreen extends StatelessWidget {
  const PortalProjectScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final palette = context.palette;
    return ListenableBuilder(
      listenable: Listenable.merge([data.projects, data.activities]),
      builder: (context, _) {
        // Only the client's own projects open here, like the portal RPCs.
        final project = PortalScope.projects(data)
            .where((p) => p.id == projectId)
            .firstOrNull;
        if (project == null) {
          return const DetailScaffold(
            title: 'Project',
            children: [
              AppEmptyState(
                icon: Icons.folder_off_outlined,
                title: 'Project not found',
                message: 'It may no longer be shared with you.',
              ),
            ],
          );
        }
        final activities = data.activities.value
            .where((activity) => activity.projectId == project.id)
            .toList();
        return DetailScaffold(
          title: 'Project',
          children: [
            Text(
              project.name,
              style: AppTextStyles.sectionTitle.copyWith(
                color: palette.foreground,
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Align(
              alignment: Alignment.centerLeft,
              child: AppStatusChip(isActive: project.isActive),
            ),
            const SizedBox(height: AppSpace.lg),
            ActivitySummaryStats(activities: activities),
            const SizedBox(height: AppSpace.lg),
            ActivitiesBlock(
              activities: activities,
              projects: [if (project.isActive) project],
              canEdit: project.isActive,
              raisedBy: RaisedBy.client,
            ),
          ],
        );
      },
    );
  }
}
