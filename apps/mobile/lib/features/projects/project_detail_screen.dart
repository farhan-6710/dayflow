import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/client_activities/activities_block.dart';
import 'package:dayflow/features/projects/notes_section.dart';
import 'package:dayflow/features/projects/project_banner.dart';
import 'package:dayflow/features/projects/project_overview.dart';
import 'package:dayflow/features/projects/reference_links_section.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/services/link_service.dart';
import 'package:dayflow/services/note_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page_scaffold.dart';
import 'package:dayflow/widgets/underline_tabs.dart';

/// One project: its banner, then the tabs Overview, Notes, References and, for
/// a client project, Activities.
class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  // What only this page shows
  late final _notes = Query(() => getNotes(widget.projectId));
  late final _links = Query(() => getLinks(widget.projectId));
  late final _activities = Query(() => getActivities(widget.projectId));

  String _tab = 'Overview';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _notes.dispose();
    _links.dispose();
    _activities.dispose();
    super.dispose();
  }

  Future<void> _load() =>
      Future.wait([_notes.load(), _links.load(), _activities.load()]);

  @override
  Widget build(BuildContext context) {
    final projects = AppDataScope.of(context).projects;
    return ListenableBuilder(
      listenable: projects,
      builder: (context, _) {
        final project = projects.data
            ?.where((project) => project.id == widget.projectId)
            .firstOrNull;
        return PageScaffold(
          title: project?.name ?? 'Project',
          onRefresh: () => Future.wait([projects.load(), _load()]),
          banner: project == null ? null : ProjectBanner(project: project),
          children: [
            LoadView(
              queries: [projects],
              builder: (context) => project == null
                  ? const AppEmptyState(
                      icon: Icons.folder_off_outlined,
                      title: 'Project not found',
                      message: 'It may have been deleted.',
                    )
                  : _content(project),
            ),
          ],
        );
      },
    );
  }

  Widget _content(Project project) {
    final isForClient = project.clientId != null;
    final tabs = [
      ...['Overview', 'Notes', 'References'],
      if (isForClient) 'Activities',
    ];
    // A project that became personal loses its Activities tab
    final tab = tabs.contains(_tab) ? _tab : 'Overview';
    return Column(
      children: [
        UnderlineTabs(
          labels: tabs,
          selected: tabs.indexOf(tab),
          onSelect: (index) => setState(() => _tab = tabs[index]),
        ),
        const SizedBox(height: AppSpace.lg),
        switch (tab) {
          'Notes' => NotesSection(projectId: project.id, notes: _notes),
          'References' => ReferenceLinksSection(
            projectId: project.id,
            links: _links,
          ),
          'Activities' => ActivitiesBlock(
            project: project,
            activities: _activities,
          ),
          _ => ProjectOverview(project: project, activities: _activities),
        },
      ],
    );
  }
}
