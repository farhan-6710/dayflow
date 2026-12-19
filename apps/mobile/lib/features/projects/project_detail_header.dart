import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/projects/project_menu.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/status_chip.dart';

/// The top of a project's page: colour, name, status, client and last update,
/// with the actions menu.
class ProjectDetailHeader extends StatelessWidget {
  const ProjectDetailHeader({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.md,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: project.color,
          child: const Icon(
            Icons.folder_outlined,
            size: 20,
            color: Colors.white,
          ),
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
              StatusChip(
                label: project.isActive ? 'Active' : 'Inactive',
                color: project.isActive
                    ? palette.success
                    : palette.mutedForeground,
              ),
              Text(
                'For ${project.clientName} · Updated '
                '${DateFormatters.mediumDate(project.updatedAt)}',
                style: AppTextStyles.label.copyWith(
                  color: palette.mutedForeground,
                ),
              ),
            ],
          ),
        ),
        ProjectMenu(
          project: project,
          onDeleted: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
