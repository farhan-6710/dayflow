import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/server_list.dart';
import 'package:dayflow/features/client_activities/activity_form.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// Add, edit, complete and delete for client activities. Each saves to the
/// list of the portal it runs in ([RaisedBy]), then toasts.
abstract final class ActivityActions {
  static const _failed = 'Could not save it';

  static ServerList<ClientActivity> _list(BuildContext context, RaisedBy side) {
    final data = AppDataScope.of(context);
    return side == RaisedBy.client ? data.portal.activities : data.activities;
  }

  /// Saves, then counts again for Home.
  static Future<bool> _save(
    BuildContext context,
    Future<void> Function() save,
    String done,
  ) {
    final data = AppDataScope.of(context);
    return saveWithToast(
      context,
      () async {
        await save();
        await data.countOpenActivities();
      },
      done: done,
      failed: _failed,
    );
  }

  static Future<void> add(
    BuildContext context, {
    required ActivityKind kind,
    required List<ActivityProject> projects,
    required RaisedBy raisedBy,
  }) async {
    final list = _list(context, raisedBy);
    final activity = await showFormSheet<ClientActivity>(
      context,
      title: 'New ${kind.singular.toLowerCase()}',
      form: ActivityForm(kind: kind, projects: projects, raisedBy: raisedBy),
    );
    if (activity == null || !context.mounted) return;
    await _save(context, () => list.create(activity), '${kind.singular} added');
  }

  static Future<void> edit(
    BuildContext context,
    ClientActivity activity,
    RaisedBy side,
  ) async {
    final list = _list(context, side);
    final edited = await showFormSheet<ClientActivity>(
      context,
      title: 'Edit ${activity.kind.singular.toLowerCase()}',
      form: ActivityForm(
        kind: activity.kind,
        projects: const [],
        raisedBy: activity.raisedBy,
        initial: activity,
      ),
    );
    if (edited == null || !context.mounted) return;
    await _save(
      context,
      () => list.save(edited),
      '${activity.kind.singular} updated',
    );
  }

  /// Completes an open activity, or reopens a completed one.
  static Future<bool> toggleDone(
    BuildContext context,
    ClientActivity activity,
    RaisedBy side,
  ) {
    final done = activity.status == ActivityStatus.completed;
    final next = activity.withStatus(
      done ? ActivityStatus.pending : ActivityStatus.completed,
    );
    final list = _list(context, side);
    return _save(
      context,
      () => list.save(next),
      done ? '${activity.kind.singular} reopened' : 'Marked as completed',
    );
  }

  /// Call only after the user confirmed.
  static Future<bool> delete(
    BuildContext context,
    ClientActivity activity,
    RaisedBy side,
  ) {
    final list = _list(context, side);
    return _save(
      context,
      () => list.delete(activity),
      '${activity.kind.singular} deleted',
    );
  }
}
