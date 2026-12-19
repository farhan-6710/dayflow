import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/projects/project_detail_screen.dart';
import 'package:dayflow/features/projects/project_menu.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// One project row: colour circle, name, client and the row menu.
/// Tapping it opens the project's page.
class ProjectListItem extends StatelessWidget {
  const ProjectListItem({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProjectDetailScreen(projectId: project.id),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.md,
          AppSpace.sm,
          AppSpace.xs,
          AppSpace.sm,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: project.color,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.folder_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    project.name,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                  Text(
                    // The word keeps status readable without the colour.
                    project.isActive
                        ? project.clientName
                        : '${project.clientName} · Inactive',
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      color: palette.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            ProjectMenu(project: project),
          ],
        ),
      ),
    );
  }
}
