import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/client_activities/activity_list.dart';
import 'package:dayflow/features/portal/portal_projects_card.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/portal_project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/cards/section_empty.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page/page_banner.dart';
import 'package:dayflow/widgets/page/page_scaffold.dart';
import 'package:dayflow/widgets/page/two_columns.dart';
import 'package:material_ui/material_ui.dart';

/// The home of the client portal: the projects freelancers share, and what is
/// still open on them.
class PortalHome extends StatelessWidget {
  const PortalHome({
    super.key,
    required this.projects,
    required this.activities,
    required this.onRefresh,
  });

  final Query<List<PortalProject>> projects;
  final Query<List<ClientActivity>> activities;
  final Future<void> Function() onRefresh;

  List<ClientActivity> get _open => [
    for (final activity in activities.data ?? const <ClientActivity>[])
      if (activity.isOpen) activity,
  ];

  String get _summary {
    final shared = projects.data;
    if (shared == null || activities.data == null) return '';
    final count = shared.length;
    final noun = count == 1 ? 'project' : 'projects';
    return '$count $noun shared with you, '
        '${_open.length} still open';
  }

  @override
  Widget build(BuildContext context) => PageScaffold(
    onRefresh: onRefresh,
    banner: PageBanner(
      child: ListenableBuilder(
        listenable: Listenable.merge([projects, activities]),
        builder: (context, _) =>
            BannerTitle(title: 'Client portal', summary: _summary),
      ),
    ),
    children: [
      LoadView(
        queries: [projects, activities],
        builder: (context) {
          final open = _open;
          return TwoColumns(
            left: PortalProjectsCard(
              projects: projects,
              onClosed: activities.load,
            ),
            right: SectionCard(
              title: 'Still open',
              summary: 'Tasks and meetings of every project',
              children: [
                const Divider(),
                if (open.isEmpty)
                  const SectionEmpty('Nothing is open right now.')
                else
                  ActivityList(
                    side: AppPortal.client,
                    activities: open,
                    canEdit: true,
                    onChanged: activities.load,
                  ),
                const SizedBox(height: AppSpace.xs),
              ],
            ),
          );
        },
      ),
    ],
  );
}
