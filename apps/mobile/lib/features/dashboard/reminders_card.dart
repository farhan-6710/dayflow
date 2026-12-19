import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/dashboard/home_card.dart';
import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/form_sheet.dart';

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
    return HomeCard(
      title: 'Reminders',
      summary: alerts.isEmpty ? 'No alerts set' : 'Your next alerts',
      addLabel: 'New reminder',
      onAdd: () => showFormSheet(
        context,
        title: 'New reminder',
        form: const ReminderForm(),
      ),
      footer: 'All reminders',
      onFooter: onOpenAll,
      children: [
        if (alerts.isEmpty) const HomeCardEmpty('Nothing will alert you.'),
        for (final (reminder, _) in alerts.take(_maxRows))
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.sm,
            ),
            child: Row(
              spacing: AppSpace.md,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: palette.tileWarm,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    size: 18,
                    color: palette.foreground,
                  ),
                ),
                Expanded(
                  child: Text(
                    reminder.title,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                ),
                Text(
                  nextReminderTime(reminder, now),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: palette.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
