import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/projects/project_banner.dart';
import 'package:dayflow/features/projects/project_tab_content.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/services/link_service.dart';
import 'package:dayflow/services/note_service.dart';
import 'package:dayflow/services/task_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page/page_scaffold.dart';
import 'package:dayflow/widgets/tabs/tab_fade_in.dart';
import 'package:dayflow/widgets/tabs/underline_tabs.dart';
import 'package:material_ui/material_ui.dart';

/// One project: its banner, then the tabs Overview, Notes, References and, for
/// a client project, Activities.
class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, required this.projectId});

  final String projectId;

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  late final _data = AppDataScope.of(context);
  late final _tasks = Query(() => getProjectTasks(widget.projectId));
  late final _notes = Query(() => getNotes(widget.projectId));
  late final _links = Query(() => getLinks(widget.projectId));
  late final _activities = Query(() => getActivities(widget.projectId));
  late final _queries = [_tasks, _notes, _links, _activities];

  String _tab = 'Overview';

  @override
  void initState() {
    super.initState();
    _data.taskQueries.add(_tasks);
    _load();
  }

  @override
  void dispose() {
    _data.taskQueries.remove(_tasks);
    for (final query in _queries) {
      query.dispose();
    }
    super.dispose();
  }

  Future<void> _load() =>
      Future.wait([for (final query in _queries) query.load()]);

  @override
  Widget build(BuildContext context) {
    final projects = _data.projects;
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
      'Overview',
      'Notes',
      'References',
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
        TabFadeIn(
          tab: tab,
          child: ProjectTabContent(
            tab: tab,
            project: project,
            tasks: _tasks,
            notes: _notes,
            links: _links,
            activities: _activities,
          ),
        ),
      ],
    );
  }
}
