import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/reminders/on_time_hint.dart';
import 'package:dayflow/features/reminders/reminder_actions.dart';
import 'package:dayflow/features/reminders/reminder_card.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// Daily Reminders: one card per reminder, from Supabase. Opened from the
/// drawer. Pull down to reload; the phone's alerts follow every change.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reminders = AppDataScope.of(context).reminders;
    return ListenableBuilder(
      listenable: Listenable.merge([
        reminders.items,
        reminders.loading,
        reminders.error,
      ]),
      builder: (context, _) {
        // Earliest time first, as on web.
        final items = [...reminders.items.value]
          ..sort(
            (a, b) =>
                TimeText.minutesOf(a.time)
                    .compareTo(TimeText.minutesOf(b.time)),
          );
        final error = reminders.error.value;
        return PageScaffold(
          title: 'Daily Reminders',
          onRefresh: reminders.load,
          actions: [
            AppAddButton(
              label: 'New reminder',
              onPressed: () => ReminderActions.add(context),
            ),
          ],
          children: [
            // A failed reload keeps the last list, under this message.
            if (error != null)
              AppEmptyState(
                icon: Icons.cloud_off_outlined,
                title: 'Reminders did not load',
                message: error,
              ),
            if (items.isNotEmpty) const OnTimeHint(),
            if (items.isEmpty && reminders.loading.value)
              const Padding(
                padding: EdgeInsets.all(AppSpace.xxl),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (items.isEmpty && error == null)
              const AppEmptyState(
                icon: Icons.event_repeat_outlined,
                title: 'No reminders',
                message: 'Add one with the + button.',
              ),
            for (final reminder in items)
              Padding(
                key: ValueKey(reminder.id),
                padding: const EdgeInsets.only(bottom: AppSpace.md),
                child: ReminderCard(reminder: reminder),
              ),
          ],
        );
      },
    );
  }
}
