import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/client_activities/activities_block.dart';
import 'package:dayflow/features/client_activities/activity_summary_stats.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';
import 'package:dayflow/widgets/load_error.dart';

/// One shared project in the portal: who shares it, and the activities.
/// The client can raise tasks and meetings, edit only those, and chat.
class PortalProjectScreen extends StatelessWidget {
  const PortalProjectScreen({super.key, required this.projectId});

  final String projectId;

  @override
  Widget build(BuildContext context) {
    final portal = AppDataScope.of(context).portal;
    final palette = context.palette;
    return ListenableBuilder(
      listenable: portal.changes,
      builder: (context, _) {
        // Only projects shared with the client are in this list.
        final project = portal.projectById(projectId);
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
        final activities = portal.activities.value
            .where((activity) => activity.projectId == project.id)
            .toList();
        return DetailScaffold(
          title: 'Project',
          onRefresh: portal.load,
          children: [
            LoadError(list: portal.activities),
            Text(
              project.name,
              style: AppTextStyles.sectionTitle.copyWith(
                color: palette.foreground,
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(
              'Shared by ${project.freelancer}',
              style: AppTextStyles.label.copyWith(
                color: palette.mutedForeground,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            ActivitySummaryStats(activities: activities),
            const SizedBox(height: AppSpace.lg),
            ActivitiesBlock(
              activities: activities,
              projects: [(id: project.id, name: project.name)],
              raisedBy: RaisedBy.client,
            ),
          ],
        );
      },
    );
  }
}
