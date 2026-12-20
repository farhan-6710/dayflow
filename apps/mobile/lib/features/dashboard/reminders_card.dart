import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/features/dashboard/empty_slot.dart';
import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/features/dashboard/reminder_line.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/section_card.dart';

/// The next few reminders, and when each one alerts. One that won't ring
/// says why, so the card is only empty when there are no reminders at all.
class RemindersCard extends StatelessWidget {
  const RemindersCard({
    super.key,
    required this.reminders,
    required this.onOpenAll,
  });

  static const _maxRows = 3;

  final List<Reminder> reminders;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final hasAlerts = nextAlerts(reminders, now).isNotEmpty;
    void add() => showFormSheet(
      context,
      title: 'New reminder',
      form: const ReminderForm(),
    );
    return SectionCard(
      title: 'Reminders',
      summary: reminders.isEmpty
          ? 'Your phone alerts you on time'
          : hasAlerts
          ? 'Your next alerts'
          : 'None is coming up',
      trailing: reminders.isEmpty
          ? null
          : AppAddButton(label: 'New reminder', onPressed: add),
      footer: reminders.isEmpty ? null : 'All reminders',
      onFooter: onOpenAll,
      children: [
        if (reminders.isEmpty)
          EmptySlot(
            icon: AppIcons.reminders,
            title: 'Add your first reminder',
            hint: 'Like “Send invoices, every Friday”',
            onTap: add,
          ),
        for (final reminder in sortedByNext(reminders, now).take(_maxRows))
          ReminderLine(reminder: reminder, now: now),
      ],
    );
  }
}
