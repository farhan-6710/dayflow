import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_routes.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_row_menu.dart';
import 'package:dayflow/widgets/project_actions.dart';

/// One project row: colour circle, name, client and the row menu.
/// Tapping it opens the project's page.
class ProjectListItem extends StatelessWidget {
  const ProjectListItem({
    super.key,
    required this.project,
    required this.clientName,
  });

  final Project project;

  /// The client's company, or "Personal".
  final String clientName;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: () =>
          Navigator.of(context)
              .pushNamed(AppRoutes.project, arguments: project.id),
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
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: project.color,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.folder_outlined,
                color: Colors.white,
                size: 24,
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
                    project.isActive ? clientName : '$clientName · Inactive',
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      color: palette.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            AppRowMenu(
              itemName: project.name,
              onEdit: () => ProjectActions.edit(context, project),
              onDelete: () => ProjectActions.delete(context, project),
            ),
          ],
        ),
      ),
    );
  }
}
