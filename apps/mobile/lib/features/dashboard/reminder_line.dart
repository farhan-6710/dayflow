import 'package:dayflow/features/reminders/reminder_icon.dart';
import 'package:dayflow/features/reminders/reminder_menu.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/saving_row.dart';
import 'package:dayflow/widgets/soft_chip.dart';
import 'package:material_ui/material_ui.dart';

/// One reminder: its title and when it rings next, or, muted, why it won't.
class ReminderLine extends StatelessWidget {
  const ReminderLine({super.key, required this.reminder, required this.now});

  final Reminder reminder;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isComing = reminder.firstAlerts(now).isNotEmpty;
    return SavingRow(
      id: reminder.id,
      child: Padding(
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
                      color: isComing
                          ? palette.foreground
                          : palette.mutedForeground,
                    ),
                  ),
                  if (isComing)
                    SoftChip(nextReminderTime(reminder, now))
                  else
                    Text(
                      nextReminderLabel(reminder, now),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: palette.mutedForeground,
                      ),
                    ),
                ],
              ),
            ),
            ReminderMenu(reminder: reminder),
          ],
        ),
      ),
    );
  }
}
