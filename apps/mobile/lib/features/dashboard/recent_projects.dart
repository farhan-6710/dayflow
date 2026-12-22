import 'package:dayflow/features/dashboard/projects_empty.dart';
import 'package:dayflow/features/projects/project_detail_screen.dart';
import 'package:dayflow/features/projects/project_icon.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/cards/app_card.dart';
import 'package:dayflow/widgets/page/two_columns.dart';
import 'package:material_ui/material_ui.dart';

/// The active projects that changed last, side by side.
class RecentProjects extends StatelessWidget {
  const RecentProjects({
    super.key,
    required this.projects,
    required this.onOpenAll,
  });

  static const _max = 6;

  final List<Project> projects;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    final recent = projects.where((project) => project.isActive).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    if (recent.isEmpty) {
      return ProjectsEmpty(isFirst: projects.isEmpty, onOpenAll: onOpenAll);
    }
    final isWide = MediaQuery.sizeOf(context).width >= TwoColumns.minWidth;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent projects',
                style: AppTextStyles.sectionTitle.copyWith(
                  color: context.palette.foreground,
                ),
              ),
            ),
            TextButton(
              onPressed: onOpenAll,
              child: const Text('See all', semanticsLabel: 'See all projects'),
            ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          // On a phone the tiles run to the screen edge, not only to the margin
          clipBehavior: isWide ? Clip.hardEdge : Clip.none,
          child: Row(
            spacing: AppSpace.md,
            children: [
              for (final project in recent.take(_max))
                _ProjectTile(key: ValueKey(project.id), project: project),
            ],
          ),
        ),
      ],
    );
  }
}

/// One project: its icon, name and client. Tapping opens it.
class _ProjectTile extends StatelessWidget {
  const _ProjectTile({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: 152,
      child: AppCard(
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ProjectDetailScreen(projectId: project.id),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ProjectIcon(colorHex: project.colorHex, size: 34),
                const SizedBox(height: AppSpace.sm),
                Text(
                  project.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: palette.foreground,
                  ),
                ),
                Text(
                  project.clientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: palette.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
