import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/client_activities/activities_block.dart';
import 'package:dayflow/features/client_activities/activity_summary_stats.dart';
import 'package:dayflow/features/clients/client_chat.dart';
import 'package:dayflow/features/clients/client_overview.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/project_actions.dart';
import 'package:dayflow/widgets/project_list.dart';

/// The client page's tabs, as on web.
enum ClientSection {
  overview('Overview'),
  projects('Projects'),
  activities('Activities'),
  conversation('Conversation');

  const ClientSection(this.label);

  final String label;
}

/// The content of the chosen client tab.
class ClientSections extends StatelessWidget {
  const ClientSections({
    super.key,
    required this.client,
    required this.section,
  });

  final Client client;
  final ClientSection section;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final projects = data.projects.value
        .where((project) => project.clientId == client.id)
        .toList();
    final projectIds = {for (final project in projects) project.id};
    final activities = data.activities.value
        .where((activity) => projectIds.contains(activity.projectId))
        .toList();
    return switch (section) {
      ClientSection.overview => Column(
        spacing: AppSpace.lg,
        children: [
          ActivitySummaryStats(activities: activities),
          ClientOverview(client: client),
        ],
      ),
      ClientSection.projects => Column(
        spacing: AppSpace.sm,
        children: [
          AppSectionHeader(
            title: 'Projects',
            // Only active clients take new projects, as on web.
            trailing: client.isActive
                ? AppIconButton(
                    icon: Icons.add_rounded,
                    label: 'New project for ${client.company}',
                    onPressed: () =>
                        ProjectActions.add(context, fixedClientId: client.id),
                  )
                : null,
          ),
          ProjectList(
            projects: projects,
            emptyMessage: 'No projects for this client yet.',
          ),
        ],
      ),
      ClientSection.activities => ActivitiesBlock(
        activities: activities,
        projects: projects.where((project) => project.isActive).toList(),
        canEdit: client.isActive,
      ),
      ClientSection.conversation => ClientChat(
        clientId: client.id,
        clientName: client.company,
        messages: data.messages.value
            .where((message) => message.clientId == client.id)
            .toList(),
      ),
    };
  }
}
