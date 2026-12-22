import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/features/dashboard/empty_slot.dart';
import 'package:dayflow/features/dashboard/reminder_line.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:material_ui/material_ui.dart';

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

  String _summary(DateTime now) {
    if (reminders.isEmpty) return 'Your phone alerts you on time';
    final hasAlerts = nextAlerts(reminders, now).isNotEmpty;
    return hasAlerts ? 'Your next alerts' : 'None is coming up';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isEmpty = reminders.isEmpty;
    void add() => showFormSheet(
      context,
      title: 'New reminder',
      form: const ReminderForm(),
    );
    return SectionCard(
      title: 'Reminders',
      summary: _summary(now),
      trailing: isEmpty
          ? null
          : AppAddButton(label: 'New reminder', onPressed: add),
      footer: isEmpty ? null : 'All reminders',
      onFooter: onOpenAll,
      children: [
        if (isEmpty)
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
