import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/features/reminders/reminder_icon.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/features/reminders/weekday_chips.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/reminder_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_row_menu.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// One reminder in the list: icon, title, description, next time and repeat days.
class ReminderRow extends StatelessWidget {
  const ReminderRow({super.key, required this.reminder});

  final Reminder reminder;

  Future<void> _delete(BuildContext context) async {
    final reminders = AppDataScope.of(context).reminders;
    await saveWithToast(context, () async {
      await deleteReminder(reminder.id);
      await reminders.load();
    }, done: 'Reminder deleted');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isActive = reminder.isActiveOn(DateTime.now());
    return Padding(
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
              AppRowMenu(
                itemName: reminder.title,
                onEdit: () => showFormSheet(
                  context,
                  title: 'Edit reminder',
                  form: ReminderForm(reminder: reminder),
                ),
                onDelete: () => _delete(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            nextReminderLabel(reminder, DateTime.now()),
            style: AppTextStyles.label.copyWith(color: palette.foreground),
          ),
          const SizedBox(height: AppSpace.sm),
          WeekdayChips(days: reminder.days),
        ],
      ),
    );
  }
}
