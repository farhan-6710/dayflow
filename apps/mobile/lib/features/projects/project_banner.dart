import 'package:dayflow/features/projects/project_icon.dart';
import 'package:dayflow/features/projects/project_menu.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/saving_row.dart';
import 'package:dayflow/widgets/page/page_banner.dart';
import 'package:material_ui/material_ui.dart';

/// The banner of a project's page: its colour, name, client and status, with
/// the actions menu.
class ProjectBanner extends StatelessWidget {
  const ProjectBanner({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    final status = project.isActive ? 'Active' : 'Inactive';
    return SavingRow(
      id: project.id,
      child: PageBanner(
        child: Row(
          spacing: AppSpace.md,
          children: [
            ProjectIcon(colorHex: project.colorHex, size: 52),
            Expanded(
              child: BannerTitle(
                title: project.name,
                summary: '$status, for ${project.clientName}',
              ),
            ),
            ProjectMenu(
              project: project,
              onDeleted: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
