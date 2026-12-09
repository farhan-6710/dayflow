import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/project_list_item.dart';

/// Projects in one card, or an empty state. Used on Projects and on a
/// client's page.
class ProjectList extends StatelessWidget {
  const ProjectList({
    super.key,
    required this.projects,
    this.emptyMessage = 'Nothing matches this search or filter.',
  });

  final List<Project> projects;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) {
      return AppEmptyState(
        icon: Icons.folder_off_outlined,
        title: 'No projects',
        message: emptyMessage,
      );
    }
    final data = AppDataScope.of(context);
    return AppCard(
      child: Column(
        children: [
          for (final (index, project) in projects.indexed) ...[
            if (index > 0) const Divider(),
            ProjectListItem(
              key: ValueKey(project.id),
              project: project,
              clientName: data.clientName(project.clientId),
            ),
          ],
        ],
      ),
    );
  }
}
