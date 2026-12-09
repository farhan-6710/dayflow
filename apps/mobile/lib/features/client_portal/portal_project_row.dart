import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_routes.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_status_chip.dart';

/// A shared project: colour circle, name, a detail line and its status.
/// Tapping it opens the project in the portal.
class PortalProjectRow extends StatelessWidget {
  const PortalProjectRow({
    super.key,
    required this.project,
    required this.detail,
  });

  final Project project;

  /// For example "2 open · 3 done".
  final String detail;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: () =>
          Navigator.of(context)
              .pushNamed(AppRoutes.portalProject, arguments: project.id),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Row(
          spacing: AppSpace.md,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: project.color,
              child: const Icon(Icons.folder_outlined, color: Colors.white),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                  Text(
                    detail,
                    style: AppTextStyles.label.copyWith(
                      color: palette.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            AppStatusChip(isActive: project.isActive),
          ],
        ),
      ),
    );
  }
}
