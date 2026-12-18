import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/project_form.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// Add, edit, status and delete for projects, shared by the project list,
/// the project page and a client's page. Each one saves, then toasts.
abstract final class ProjectActions {
  static const _failed = 'Could not save the project';

  static Future<void> add(BuildContext context, {String? fixedClientId}) async {
    final projects = AppDataScope.of(context).projects;
    final project = await showFormSheet<Project>(
      context,
      title: 'New project',
      form: ProjectForm(fixedClientId: fixedClientId),
    );
    if (project == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => projects.create(project),
      done: 'Project added',
      failed: _failed,
    );
  }

  static Future<void> edit(BuildContext context, Project project) async {
    final projects = AppDataScope.of(context).projects;
    final edited = await showFormSheet<Project>(
      context,
      title: 'Edit project',
      form: ProjectForm(initial: project),
    );
    if (edited == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => projects.save(edited),
      done: 'Project updated',
      failed: _failed,
    );
  }

  static Future<bool> toggleActive(BuildContext context, Project project) =>
      saveWithToast(
        context,
        () =>
            AppDataScope.of(context).projects
                .save(project.copyWith(isActive: !project.isActive)),
        done: project.isActive
            ? 'Project marked inactive'
            : 'Project marked active',
        failed: _failed,
      );

  /// Call only after the user confirmed. Returns whether it is gone.
  static Future<bool> delete(BuildContext context, Project project) =>
      saveWithToast(
        context,
        () => AppDataScope.of(context).deleteProject(project),
        done: 'Project deleted',
        failed: 'Could not delete the project',
      );
}
