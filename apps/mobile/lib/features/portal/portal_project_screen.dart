import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/client_activities/activities_section.dart';
import 'package:dayflow/features/projects/project_icon.dart';
import 'package:dayflow/features/projects/project_tasks.dart';
import 'package:dayflow/models/activity_side.dart';
import 'package:dayflow/models/portal_project.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/services/portal_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page/page_banner.dart';
import 'package:dayflow/widgets/page/page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// One shared project: the freelancer's tasks (to read), then its client
/// tasks, meetings and the chat with the freelancer.
class PortalProjectScreen extends StatefulWidget {
  const PortalProjectScreen({
    super.key,
    required this.projectId,
    required this.projects,
  });

  final String projectId;

  /// All shared projects. This one is gone once it is no longer shared.
  final Query<List<PortalProject>> projects;

  @override
  State<PortalProjectScreen> createState() => _PortalProjectScreenState();
}

class _PortalProjectScreenState extends State<PortalProjectScreen> {
  late final _activities = Query(() => getActivities(widget.projectId));
  final _tasks = Query(getPortalTasks);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _activities.dispose();
    _tasks.dispose();
    super.dispose();
  }

  Future<void> _load() => Future.wait([_activities.load(), _tasks.load()]);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.projects,
    builder: (context, _) {
      final project = widget.projects.data
          ?.where((project) => project.id == widget.projectId)
          .firstOrNull;
      return PageScaffold(
        title: project?.name ?? 'Project',
        onRefresh: () => Future.wait([widget.projects.load(), _load()]),
        banner: project == null ? null : _banner(project),
        children: [
          LoadView(
            queries: [widget.projects],
            builder: (context) => project == null
                ? const AppEmptyState(
                    icon: Icons.folder_off_outlined,
                    title: 'Project not found',
                    message: 'It may no longer be shared with you.',
                  )
                : Column(
                    spacing: AppSpace.lg,
                    children: [
                      LoadView(
                        queries: [_tasks],
                        builder: (context) => ProjectTasks(
                          tasks: [
                            for (final task in _tasks.data!)
                              if (task.projectId == project.id) task,
                          ],
                        ),
                      ),
                      ActivitiesSection(
                        side: ActivitySide.client,
                        projectId: project.id,
                        summary: 'Your work with ${project.providerName}',
                        activities: _activities,
                      ),
                    ],
                  ),
          ),
        ],
      );
    },
  );

  Widget _banner(PortalProject project) => PageBanner(
    child: Row(
      spacing: AppSpace.md,
      children: [
        ProjectIcon(colorHex: project.colorHex, size: 52),
        Expanded(
          child: BannerTitle(
            title: project.name,
            summary: 'Shared by ${project.providerName}',
          ),
        ),
      ],
    ),
  );
}
