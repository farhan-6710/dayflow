import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_portal/portal_gate.dart';
import 'package:dayflow/features/client_portal/portal_project_row.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';

/// Everything freelancers have shared with the client.
class PortalProjectsScreen extends StatelessWidget {
  const PortalProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PortalGate(
      title: 'Projects',
      children: (context, portal) {
        final projects = portal.projects.value;
        if (projects.isEmpty) {
          return const [
            AppEmptyState(
              icon: Icons.folder_off_outlined,
              title: 'No shared projects',
              message: 'Projects your freelancer shares with you show here.',
            ),
          ];
        }
        return [
          AppCard(
            child: Column(
              children: [
                for (final (index, project) in projects.indexed) ...[
                  if (index > 0) const Divider(),
                  PortalProjectRow(
                    key: ValueKey(project.id),
                    project: project,
                    detail: 'Shared by ${project.freelancer}',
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
