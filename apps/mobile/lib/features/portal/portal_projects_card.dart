import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/portal/portal_project_screen.dart';
import 'package:dayflow/features/projects/project_icon.dart';
import 'package:dayflow/models/portal_project.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/cards/section_empty.dart';
import 'package:material_ui/material_ui.dart';

/// The shared projects, with the freelancer of each. Tapping one opens it.
class PortalProjectsCard extends StatelessWidget {
  const PortalProjectsCard({
    super.key,
    required this.projects,
    required this.onClosed,
  });

  final Query<List<PortalProject>> projects;

  /// Back from a project, where something may have changed.
  final VoidCallback onClosed;

  Future<void> _open(BuildContext context, PortalProject project) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            PortalProjectScreen(projectId: project.id, projects: projects),
      ),
    );
    if (context.mounted) onClosed();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shared = projects.data!;
    return SectionCard(
      title: 'Your projects',
      summary: 'Shared with you by your freelancers',
      children: [
        if (shared.isEmpty)
          const SectionEmpty('No project is shared with you right now.'),
        for (final project in shared) ...[
          const Divider(),
          ListTile(
            leading: ProjectIcon(colorHex: project.colorHex),
            title: Text(
              project.name,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.cardTitle.copyWith(
                color: palette.foreground,
              ),
            ),
            subtitle: Text(
              'Shared by ${project.providerName}',
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label.copyWith(
                color: palette.mutedForeground,
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: palette.mutedForeground,
            ),
            onTap: () => _open(context, project),
          ),
        ],
      ],
    );
  }
}
