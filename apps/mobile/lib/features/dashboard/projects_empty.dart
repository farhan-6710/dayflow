import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/features/dashboard/empty_slot.dart';
import 'package:dayflow/features/projects/project_form.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/section_card.dart';

/// In place of the recent projects when none is active.
class ProjectsEmpty extends StatelessWidget {
  const ProjectsEmpty({
    super.key,
    required this.isFirst,
    required this.onOpenAll,
  });

  /// The user has no project at all, so there is no list to open.
  final bool isFirst;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) => SectionCard(
    title: 'Projects',
    summary: 'Work for clients, or your own',
    footer: isFirst ? null : 'All projects',
    onFooter: onOpenAll,
    children: [
      EmptySlot(
        icon: AppIcons.projects,
        title: isFirst ? 'Add your first project' : 'Add a project',
        hint: isFirst ? 'Like “Website for a café”' : 'None is active now',
        onTap: () => showFormSheet(
          context,
          title: 'New project',
          form: const ProjectForm(),
        ),
      ),
    ],
  );
}
