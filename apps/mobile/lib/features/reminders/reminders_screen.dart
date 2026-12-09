import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/reminders/reminder_card.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// Daily Reminders: one card per reminder. Opened from the drawer.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final store = AppDataScope.of(context).reminders;
    final reminder = await showFormSheet<Reminder>(
      context,
      title: 'New reminder',
      form: const ReminderForm(),
    );
    if (reminder == null || !context.mounted) return;
    store.add(reminder);
    showAppToast(context, 'Reminder added');
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AppDataScope.of(context).reminders,
      builder: (context, reminders, _) => PageScaffold(
        title: 'Daily Reminders',
        actions: [
          AppAddButton(label: 'New reminder', onPressed: () => _add(context)),
        ],
        children: [
          if (reminders.isEmpty)
            const AppEmptyState(
              icon: Icons.event_repeat_outlined,
              title: 'No reminders',
              message: 'Add one with the + button.',
            ),
          for (final reminder in reminders)
            Padding(
              key: ValueKey(reminder.id),
              padding: const EdgeInsets.only(bottom: AppSpace.md),
              child: ReminderCard(reminder: reminder),
            ),
        ],
      ),
    );
  }
}
