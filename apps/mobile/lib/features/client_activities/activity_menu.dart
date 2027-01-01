import 'package:dayflow/features/client_activities/activity_meeting_form.dart';
import 'package:dayflow/features/client_activities/activity_task_form.dart';
import 'package:dayflow/models/activity_options.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/menus/app_row_menu.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The three dots of a task or meeting: Edit, Mark completed or Reopen, and
/// Delete.
class ActivityMenu extends StatelessWidget {
  const ActivityMenu({
    super.key,
    required this.activity,
    required this.onChanged,
  });

  final ClientActivity activity;

  /// Loads the activities again.
  final Future<void> Function() onChanged;

  void _edit(BuildContext context) => showFormSheet(
    context,
    title: activity is ActivityTask ? 'Edit task' : 'Edit meeting',
    form: switch (activity) {
      final ActivityTask task => ActivityTaskForm(
        projectId: task.projectId,
        task: task,
        onSaved: onChanged,
      ),
      final ActivityMeeting meeting => ActivityMeetingForm(
        projectId: meeting.projectId,
        meeting: meeting,
        onSaved: onChanged,
      ),
    },
  );

  Future<void> _toggleDone(BuildContext context) => saveWithToast(
    context,
    () async {
      await updateActivityStatus(
        activity,
        activity.isOpen ? ActivityStatus.completed : ActivityStatus.pending,
      );
      await onChanged();
    },
    done: activity.isOpen ? 'Marked as completed' : 'Reopened',
    savingText: activity.isOpen ? 'Marking as completed' : 'Reopening',
    item: activity.title,
    savingRowId: activity.id,
  );

  Future<void> _delete(BuildContext context) => saveWithToast(
    context,
    () async {
      await deleteActivity(activity);
      await onChanged();
    },
    done: activity is ActivityTask ? 'Task deleted' : 'Meeting deleted',
    savingText: activity is ActivityTask ? 'Deleting task' : 'Deleting meeting',
    item: activity.title,
    savingRowId: activity.id,
  );

  @override
  Widget build(BuildContext context) {
    return AppRowMenu(
      itemName: activity.title,
      onEdit: () => _edit(context),
      onDelete: () => _delete(context),
      extra: (
        label: activity.isOpen ? 'Mark completed' : 'Reopen',
        icon: activity.isOpen
            ? Icons.check_circle_outline_rounded
            : Icons.replay_rounded,
        onSelected: () => _toggleDone(context),
      ),
    );
  }
}
