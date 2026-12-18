import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/client_activities/activities_block.dart';
import 'package:dayflow/features/client_activities/activity_summary_stats.dart';
import 'package:dayflow/features/projects/notes_section.dart';
import 'package:dayflow/features/projects/project_overview.dart';
import 'package:dayflow/features/projects/reference_links_section.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';

/// The project page's tabs. Activities shows only on client projects.
enum ProjectSection {
  overview('Overview'),
  notes('Notes'),
  references('References'),
  activities('Activities');

  const ProjectSection(this.label);

  final String label;
}

/// The content of the chosen project tab.
class ProjectSections extends StatelessWidget {
  const ProjectSections({
    super.key,
    required this.project,
    required this.section,
  });

  final Project project;
  final ProjectSection section;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final activities = data.activities.value
        .where((activity) => activity.projectId == project.id)
        .toList();
    return switch (section) {
      ProjectSection.overview => Column(
        spacing: AppSpace.lg,
        children: [
          if (project.clientId != null)
            ActivitySummaryStats(activities: activities),
          ProjectOverview(
            project: project,
            clientName: data.clientName(project.clientId),
          ),
        ],
      ),
      ProjectSection.notes => NotesSection(
        projectId: project.id,
        notes: data.notes.value
            .where((note) => note.projectId == project.id)
            .toList(),
      ),
      ProjectSection.references => ReferenceLinksSection(
        projectId: project.id,
        links: data.links.value
            .where((link) => link.projectId == project.id)
            .toList(),
      ),
      // An inactive project keeps its history but takes no new work.
      ProjectSection.activities => ActivitiesBlock(
        activities: activities,
        projects: [(id: project.id, name: project.name)],
        canEdit: project.isActive,
      ),
    };
  }
}
