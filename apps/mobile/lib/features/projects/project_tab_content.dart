import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/client_activities/activities_section.dart';
import 'package:dayflow/features/projects/notes_section.dart';
import 'package:dayflow/features/projects/project_overview.dart';
import 'package:dayflow/features/projects/project_tasks.dart';
import 'package:dayflow/features/projects/reference_links_section.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/note.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// What the open tab of a project shows. The Overview also lists its tasks.
class ProjectTabContent extends StatelessWidget {
  const ProjectTabContent({
    super.key,
    required this.tab,
    required this.project,
    required this.notes,
    required this.links,
    required this.activities,
  });

  final String tab;
  final Project project;
  final Query<List<Note>> notes;
  final Query<List<ReferenceLink>> links;
  final Query<List<ClientActivity>> activities;

  @override
  Widget build(BuildContext context) => switch (tab) {
    'Notes' => NotesSection(projectId: project.id, notes: notes),
    'References' => ReferenceLinksSection(projectId: project.id, links: links),
    'Activities' => ActivitiesSection(
      projectId: project.id,
      summary: project.isActive
          ? 'Work for ${project.clientName}'
          : 'Read-only while the project is inactive',
      canEdit: project.isActive,
      activities: activities,
    ),
    _ => Column(
      spacing: AppSpace.lg,
      children: [
        ProjectOverview(project: project, activities: activities),
        ListenableBuilder(
          listenable: AppDataScope.of(context).tasks,
          builder: (context, _) => ProjectTasks(
            projectId: project.id,
            tasks: [
              for (final task in AppDataScope.of(context).tasks.data ?? [])
                if (task.projectId == project.id) task,
            ],
          ),
        ),
      ],
    ),
  };
}
