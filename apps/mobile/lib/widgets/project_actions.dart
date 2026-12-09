import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/project_form.dart';

/// Add, edit, status and delete for projects, shared by the project list,
/// the project page and a client's page. Each one saves and toasts.
abstract final class ProjectActions {
  static Future<void> add(BuildContext context, {String? fixedClientId}) async {
    final store = AppDataScope.of(context).projects;
    final project = await showFormSheet<Project>(
      context,
      title: 'New project',
      form: ProjectForm(fixedClientId: fixedClientId),
    );
    if (project == null || !context.mounted) return;
    store.add(project);
    showAppToast(context, 'Project added');
  }

  static Future<void> edit(BuildContext context, Project project) async {
    final store = AppDataScope.of(context).projects;
    final edited = await showFormSheet<Project>(
      context,
      title: 'Edit project',
      form: ProjectForm(initial: project),
    );
    if (edited == null || !context.mounted) return;
    store.update(edited);
    showAppToast(context, 'Project updated');
  }

  static void toggleActive(BuildContext context, Project project) {
    AppDataScope.of(context).projects
        .update(project.copyWith(isActive: !project.isActive));
    showAppToast(
      context,
      project.isActive ? 'Project marked inactive' : 'Project marked active',
    );
  }

  /// Call only after the user confirmed. Also deletes the project's links.
  static void delete(BuildContext context, Project project) {
    AppDataScope.of(context).deleteProject(project.id);
    showAppToast(context, 'Project deleted');
  }
}
