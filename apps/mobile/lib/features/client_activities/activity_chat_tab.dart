import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_activities/activity_chat.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';
import 'package:dayflow/widgets/app_empty_state.dart';

/// The Chat tab: the project's chat, with a choice when there are several.
class ActivityChatTab extends StatefulWidget {
  const ActivityChatTab({
    super.key,
    required this.projects,
    required this.side,
    required this.canEdit,
  });

  final List<ActivityProject> projects;
  final RaisedBy side;
  final bool canEdit;

  @override
  State<ActivityChatTab> createState() => _ActivityChatTabState();
}

class _ActivityChatTabState extends State<ActivityChatTab> {
  /// Null until the user chooses, which means the first project.
  String? _chosenId;

  @override
  Widget build(BuildContext context) {
    final projects = widget.projects;
    if (projects.isEmpty) {
      return const AppEmptyState(
        icon: Icons.forum_outlined,
        title: 'No chat here',
        message: 'Every active project has its own chat.',
      );
    }
    final isThere = projects.any((project) => project.id == _chosenId);
    final projectId = isThere ? _chosenId! : projects.first.id;
    return Column(
      spacing: AppSpace.sm,
      children: [
        if (projects.length > 1)
          AppDropdownField<String>(
            label: 'Project',
            value: projectId,
            options: [
              for (final project in projects) (project.id, project.name),
            ],
            onChanged: (id) => setState(() => _chosenId = id),
          ),
        ActivityChat(
          key: ValueKey(projectId),
          projectId: projectId,
          side: widget.side,
          canEdit: widget.canEdit,
        ),
      ],
    );
  }
}
