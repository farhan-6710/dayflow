import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// Add, edit and delete for reminders. Each saves to Supabase, then toasts.
abstract final class ReminderActions {
  static const _failed = 'Could not save the reminder';

  static Future<void> add(BuildContext context) async {
    final reminders = AppDataScope.of(context).reminders;
    final reminder = await showFormSheet<Reminder>(
      context,
      title: 'New reminder',
      form: const ReminderForm(),
    );
    if (reminder == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => reminders.add(reminder),
      done: 'Reminder added',
      failed: _failed,
    );
  }

  static Future<void> edit(BuildContext context, Reminder reminder) async {
    final reminders = AppDataScope.of(context).reminders;
    final edited = await showFormSheet<Reminder>(
      context,
      title: 'Edit reminder',
      form: ReminderForm(initial: reminder),
    );
    if (edited == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => reminders.update(edited),
      done: 'Reminder updated',
      failed: _failed,
    );
  }

  /// [AppRowMenu] has already confirmed it.
  static Future<void> delete(BuildContext context, Reminder reminder) =>
      saveWithToast(
        context,
        () => AppDataScope.of(context).reminders.remove(reminder.id),
        done: 'Reminder deleted',
        failed: 'Could not delete the reminder',
      );
}
