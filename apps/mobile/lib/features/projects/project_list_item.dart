import 'package:dayflow/features/projects/project_detail_screen.dart';
import 'package:dayflow/features/projects/project_icon.dart';
import 'package:dayflow/features/projects/project_menu.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/saving_row.dart';
import 'package:dayflow/widgets/title_and_note.dart';
import 'package:material_ui/material_ui.dart';

/// One project row: colour circle, name, client and the row menu.
/// Tapping it opens the project's page.
class ProjectListItem extends StatelessWidget {
  const ProjectListItem({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return SavingRow(
      id: project.id,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ProjectDetailScreen(projectId: project.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.sm,
            AppSpace.xs,
            AppSpace.sm,
          ),
          child: Row(
            children: [
              ProjectIcon(colorHex: project.colorHex),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: TitleAndNote(
                  title: project.name,
                  titleStyle: AppTextStyles.cardTitle,
                  // The word keeps status readable without the colour.
                  note: project.isActive
                      ? project.clientName
                      : '${project.clientName} · Inactive',
                  noteStyle: AppTextStyles.label,
                  spacing: 2,
                ),
              ),
              ProjectMenu(project: project),
            ],
          ),
        ),
      ),
    );
  }
}
