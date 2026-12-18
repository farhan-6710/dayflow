import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_row_menu.dart';
import 'package:dayflow/widgets/app_status_chip.dart';
import 'package:dayflow/widgets/project_actions.dart';

/// Colour circle, name, status, client and last update, with the actions menu
/// (Edit, Mark active or inactive, Delete).
class ProjectDetailHeader extends StatelessWidget {
  const ProjectDetailHeader({
    super.key,
    required this.project,
    required this.clientName,
  });

  final Project project;
  final String clientName;

  Future<void> _delete(BuildContext context) async {
    final navigator = Navigator.of(context);
    // The project is gone, so leave its page.
    if (await ProjectActions.delete(context, project)) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.md,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: project.color,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.folder_outlined, color: Colors.white),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.xs,
            children: [
              Text(
                project.name,
                style: AppTextStyles.sectionTitle.copyWith(
                  color: palette.foreground,
                ),
              ),
              AppStatusChip(isActive: project.isActive),
              Text(
                'For $clientName · Updated '
                '${DateFormatters.mediumDate(project.updatedAt)}',
                style: AppTextStyles.label.copyWith(
                  color: palette.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        AppRowMenu(
          itemName: project.name,
          deleteMessage: "Its notes, links, activities and chat go too. This can't be undone.",
          onEdit: () => ProjectActions.edit(context, project),
          onDelete: () => _delete(context),
          extra: [
            (
              label: project.isActive ? 'Mark inactive' : 'Mark active',
              icon: project.isActive
                  ? Icons.do_not_disturb_on_outlined
                  : Icons.check_circle_outline_rounded,
              onSelected: () => ProjectActions.toggleActive(context, project),
            ),
          ],
        ),
      ],
    );
  }
}
