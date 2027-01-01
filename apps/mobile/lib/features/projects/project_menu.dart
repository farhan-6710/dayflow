import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/projects/project_form.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/services/project_service.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/menus/app_row_menu.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The three dots of a project, in the list and on its page: Edit, Mark active
/// or inactive, and Delete.
class ProjectMenu extends StatelessWidget {
  const ProjectMenu({super.key, required this.project, this.onDeleted});

  final Project project;

  /// Lets the project's page close once the project is gone.
  final VoidCallback? onDeleted;

  Future<void> _toggleActive(BuildContext context) async {
    final projects = AppDataScope.of(context).projects;
    await saveWithToast(
      context,
      () async {
        await updateProjectStatus(project.id, isActive: !project.isActive);
        await projects.load();
      },
      done: project.isActive ? 'Marked inactive' : 'Marked active',
      savingText: project.isActive ? 'Marking inactive' : 'Marking active',
      item: project.name,
      savingRowId: project.id,
    );
  }

  Future<void> _delete(BuildContext context) async {
    final projects = AppDataScope.of(context).projects;
    final deleted = await saveWithToast(
      context,
      () => deleteProject(project.id),
      done: 'Project deleted',
      savingText: 'Deleting project',
      item: project.name,
      savingRowId: project.id,
    );
    if (!deleted) return;
    onDeleted?.call();
    await projects.load();
  }

  @override
  Widget build(BuildContext context) {
    return AppRowMenu(
      itemName: project.name,
      deleteMessage:
          "Its notes, links, activities and chat go too. This can't be undone.",
      onEdit: () => showFormSheet(
        context,
        title: 'Edit project',
        form: ProjectForm(project: project),
      ),
      onDelete: () => _delete(context),
      extra: (
        label: project.isActive ? 'Mark inactive' : 'Mark active',
        icon: project.isActive
            ? Icons.do_not_disturb_on_outlined
            : Icons.check_circle_outline_rounded,
        onSelected: () => _toggleActive(context),
      ),
    );
  }
}
