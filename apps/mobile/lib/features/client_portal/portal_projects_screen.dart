import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/client_portal/portal_project_row.dart';
import 'package:dayflow/features/client_portal/portal_scope.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// Everything the provider has shared with the client.
class PortalProjectsScreen extends StatelessWidget {
  const PortalProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([data.projects, data.activities]),
      builder: (context, _) {
        final projects = PortalScope.projects(data);
        final activities = PortalScope.activities(data);
        return PageScaffold(
          title: 'Projects',
          children: [
            if (projects.isEmpty)
              const AppEmptyState(
                icon: Icons.folder_off_outlined,
                title: 'No shared projects',
                message: 'Projects your provider shares with you show here.',
              )
            else
              AppCard(
                child: Column(
                  children: [
                    for (final (index, project) in projects.indexed) ...[
                      if (index > 0) const Divider(),
                      PortalProjectRow(
                        key: ValueKey(project.id),
                        project: project,
                        detail:
                            '${activities.where((a) => a.projectId == project.id).length} activities',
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
}
