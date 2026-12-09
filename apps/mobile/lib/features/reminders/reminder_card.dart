import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/reminders/reminder_actions.dart';
import 'package:dayflow/features/reminders/reminder_icon_tile.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/features/reminders/weekday_chips.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_row_menu.dart';

/// One reminder: icon tile, title, description, next time and repeat days.
class ReminderCard extends StatelessWidget {
  const ReminderCard({super.key, required this.reminder});

  final Reminder reminder;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isActive = reminder.isActiveOn(DateTime.now());
    return AppCard(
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
              ReminderIconTile(reminder: reminder),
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
              AppRowMenu(
                itemName: reminder.title,
                onEdit: () => ReminderActions.edit(context, reminder),
                onDelete: () => ReminderActions.delete(context, reminder),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            spacing: AppSpace.sm,
            children: [
              Icon(
                Icons.event_note_outlined,
                size: 19,
                color: palette.foreground,
              ),
              Text(
                nextReminderLabel(reminder, DateTime.now()),
                style: AppTextStyles.label.copyWith(color: palette.foreground),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          WeekdayChips(days: reminder.days),
        ],
      ),
    );
  }
}
