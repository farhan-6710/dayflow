import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/client_activities/activity_form.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// Add, edit, complete and delete for client activities. Each saves and toasts.
abstract final class ActivityActions {
  static Future<void> add(
    BuildContext context, {
    required ActivityKind kind,
    required List<Project> projects,
    required RaisedBy raisedBy,
  }) async {
    final store = AppDataScope.of(context).activities;
    final activity = await showFormSheet<ClientActivity>(
      context,
      title: 'New ${kind.singular.toLowerCase()}',
      form: ActivityForm(kind: kind, projects: projects, raisedBy: raisedBy),
    );
    if (activity == null || !context.mounted) return;
    store.add(activity);
    showAppToast(context, '${kind.singular} added');
  }

  static Future<void> edit(
    BuildContext context,
    ClientActivity activity,
    List<Project> projects,
  ) async {
    final data = AppDataScope.of(context);
    final store = data.activities;
    // Its own project stays a choice even if it is no longer active.
    final own = data.projects.byId(activity.projectId);
    final options = [
      ...projects,
      if (own != null && !projects.contains(own)) own,
    ];
    final edited = await showFormSheet<ClientActivity>(
      context,
      title: 'Edit ${activity.kind.singular.toLowerCase()}',
      form: ActivityForm(
        kind: activity.kind,
        projects: options,
        raisedBy: activity.raisedBy,
        initial: activity,
      ),
    );
    if (edited == null || !context.mounted) return;
    store.update(edited);
    showAppToast(context, '${activity.kind.singular} updated');
  }

  /// Completes an open activity, or reopens a completed one.
  static void toggleDone(BuildContext context, ClientActivity activity) {
    final done = activity.status == ActivityStatus.completed;
    AppDataScope.of(context).activities.update(
      activity.withStatus(
        done ? ActivityStatus.pending : ActivityStatus.completed,
      ),
    );
    showAppToast(
      context,
      done ? '${activity.kind.singular} reopened' : 'Marked as completed',
    );
  }

  /// Call only after the user confirmed.
  static void delete(BuildContext context, ClientActivity activity) {
    AppDataScope.of(context).activities.remove(activity.id);
    showAppToast(context, '${activity.kind.singular} deleted');
  }
}
