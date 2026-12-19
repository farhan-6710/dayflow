import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/projects/project_list_item.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';

/// The projects in one card, or [emptyMessage] when there are none.
class ProjectList extends StatelessWidget {
  const ProjectList({
    super.key,
    required this.projects,
    required this.emptyMessage,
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
    return AppCard(
      child: Column(
        children: [
          for (final (index, project) in projects.indexed) ...[
            if (index > 0) const Divider(),
            ProjectListItem(key: ValueKey(project.id), project: project),
          ],
        ],
      ),
    );
  }
}
