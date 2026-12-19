import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/features/reminders/reminder_icon.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/section_card.dart';
import 'package:dayflow/widgets/section_empty.dart';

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
    return SectionCard(
      title: 'Reminders',
      summary: alerts.isEmpty ? 'No alerts set' : 'Your next alerts',
      trailing: AppAddButton(
        label: 'New reminder',
        onPressed: () => showFormSheet(
          context,
          title: 'New reminder',
          form: const ReminderForm(),
        ),
      ),
      footer: 'All reminders',
      onFooter: onOpenAll,
      children: [
        if (alerts.isEmpty) const SectionEmpty('Nothing will alert you.'),
        for (final (reminder, _) in alerts.take(_maxRows))
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.sm,
            ),
            child: Row(
              spacing: AppSpace.md,
              children: [
                const ReminderIcon(),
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
