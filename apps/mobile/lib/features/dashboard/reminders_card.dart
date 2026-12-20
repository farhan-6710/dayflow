import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/features/dashboard/empty_slot.dart';
import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/features/reminders/reminder_icon.dart';
import 'package:dayflow/features/reminders/reminder_menu.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/section_card.dart';
import 'package:dayflow/widgets/soft_chip.dart';

/// The next few reminders, and when each one alerts.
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
    final palette = context.palette;
    final now = DateTime.now();
    final alerts = nextAlerts(reminders, now);
    void add() => showFormSheet(
      context,
      title: 'New reminder',
      form: const ReminderForm(),
    );
    return SectionCard(
      title: 'Reminders',
      summary: alerts.isEmpty
          ? 'Your phone alerts you on time'
          : 'Your next alerts',
      trailing: alerts.isEmpty
          ? null
          : AppAddButton(label: 'New reminder', onPressed: add),
      footer: reminders.isEmpty ? null : 'All reminders',
      onFooter: onOpenAll,
      children: [
        if (alerts.isEmpty)
          EmptySlot(
            icon: AppIcons.reminders,
            title: reminders.isEmpty
                ? 'Add your first reminder'
                : 'Add a reminder',
            hint: reminders.isEmpty
                ? 'Like “Send invoices, every Friday”'
                : 'None is coming up',
            onTap: add,
          ),
        for (final (reminder, _) in alerts.take(_maxRows))
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.sm,
              0,
              AppSpace.sm,
            ),
            child: Row(
              spacing: AppSpace.md,
              children: [
                const ReminderIcon(),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpace.xs,
                    children: [
                      Text(
                        reminder.title,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          color: palette.foreground,
                        ),
                      ),
                      SoftChip(nextReminderTime(reminder, now)),
                    ],
                  ),
                ),
                ReminderMenu(reminder: reminder),
              ],
            ),
          ),
      ],
    );
  }
}
