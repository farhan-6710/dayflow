import 'package:dayflow/features/reminders/reminder_icon.dart';
import 'package:dayflow/features/reminders/reminder_menu.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/features/reminders/weekday_chips.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/saving_row.dart';
import 'package:dayflow/widgets/soft_chip.dart';
import 'package:material_ui/material_ui.dart';

/// One reminder in the list: icon, title, description, next time, and its
/// repeat days or "One time".
class ReminderRow extends StatelessWidget {
  const ReminderRow({super.key, required this.reminder});

  final Reminder reminder;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final now = DateTime.now();
    final isActive = reminder.isActiveOn(now);
    return SavingRow(
      id: reminder.id,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.lg,
          AppSpace.xs,
          AppSpace.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ReminderIcon(),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpace.xs,
                    children: [
                      Text(
                        reminder.title,
                        style: AppTextStyles.cardTitle.copyWith(
                          color: isActive
                              ? palette.foreground
                              : palette.mutedForeground,
                        ),
                      ),
                      if (reminder.description.isNotEmpty)
                        Text(
                          reminder.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.label.copyWith(
                            color: palette.mutedForeground,
                          ),
                        ),
                    ],
                  ),
                ),
                ReminderMenu(reminder: reminder),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            if (isActive)
              SoftChip(nextReminderLabel(reminder, now))
            else
              Text(
                nextReminderLabel(reminder, now),
                style: AppTextStyles.label.copyWith(
                  color: palette.mutedForeground,
                ),
              ),
            const SizedBox(height: AppSpace.sm),
            if (reminder.remindOn == null)
              WeekdayChips(days: reminder.days)
            else
              Text(
                'One time',
                style: AppTextStyles.bodySmall.copyWith(
                  color: palette.mutedForeground,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
