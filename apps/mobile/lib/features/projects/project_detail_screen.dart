import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/projects/project_detail_header.dart';
import 'package:dayflow/features/projects/project_sections.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';
import 'package:dayflow/widgets/load_error.dart';
import 'package:dayflow/widgets/underline_tabs.dart';

/// One project: header with its actions, then Overview, Notes, References
/// and, for a client project, Activities. Links and activities load when the
/// page opens.
class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  ProjectSection _section = ProjectSection.overview;

  @override
  void initState() {
    super.initState();
    // After the first frame: loading tells the widgets that are being built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final data = AppDataScope.of(context);
    final id = widget.projectId;
    await Future.wait([
      data.links.loadPart(
        () => data.services.links.fetchFor(id),
        (link) => link.projectId == id,
      ),
      data.activities.loadPart(
        () => data.services.activities.fetchForProject(id),
        (activity) => activity.projectId == id,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        data.projects,
        data.clients,
        data.links,
        data.notes,
        data.activities,
      ]),
      builder: (context, _) {
        final project = data.projects.byId(widget.projectId);
        // Shown for a moment after a delete, before the page closes.
        if (project == null) {
          return const DetailScaffold(
            title: 'Project',
            children: [
              AppEmptyState(
                icon: Icons.folder_off_outlined,
                title: 'Project not found',
                message: 'It may have been deleted.',
              ),
            ],
          );
        }
        final sections = [
          for (final section in ProjectSection.values)
            if (section != ProjectSection.activities ||
                project.clientId != null)
              section,
        ];
        // A project that became personal loses its Activities tab.
        final current = sections.contains(_section)
            ? _section
            : ProjectSection.overview;
        return DetailScaffold(
          title: 'Project',
          onRefresh: _load,
          children: [
            for (final list in [data.links, data.activities])
              LoadError(list: list),
            ProjectDetailHeader(
              project: project,
              clientName: data.clientName(project.clientId),
            ),
            const SizedBox(height: AppSpace.md),
            UnderlineTabs(
              labels: [for (final section in sections) section.label],
              selected: sections.indexOf(current),
              onSelect: (index) => setState(() => _section = sections[index]),
            ),
            const SizedBox(height: AppSpace.lg),
            ProjectSections(project: project, section: current),
          ],
        );
      },
    );
  }
}
