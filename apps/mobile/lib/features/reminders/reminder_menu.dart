import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/reminder_service.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/menus/app_row_menu.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The three dots of a reminder, on Home and on its own page: Edit and Delete.
class ReminderMenu extends StatelessWidget {
  const ReminderMenu({super.key, required this.reminder});

  final Reminder reminder;

  Future<void> _delete(BuildContext context) async {
    final reminders = AppDataScope.of(context).reminders;
    await saveWithToast(
      context,
      () async {
        await deleteReminder(reminder.id);
        await reminders.load();
      },
      done: 'Reminder deleted',
      savingText: 'Deleting reminder',
      item: reminder.title,
      savingRowId: reminder.id,
    );
  }

  @override
  Widget build(BuildContext context) => AppRowMenu(
    itemName: reminder.title,
    onEdit: () => showFormSheet(
      context,
      title: 'Edit reminder',
      form: ReminderForm(reminder: reminder),
    ),
    onDelete: () => _delete(context),
  );
}
