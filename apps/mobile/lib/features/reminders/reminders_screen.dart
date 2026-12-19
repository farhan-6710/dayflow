import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/reminders/reminder_card.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/alerts_hint.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// Reminders: one card each, earliest time first, as on web.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reminders = AppDataScope.of(context).reminders;
    return PageScaffold(
      onRefresh: reminders.load,
      actions: [
        AppAddButton(
          label: 'New reminder',
          onPressed: () => showFormSheet(
            context,
            title: 'New reminder',
            form: const ReminderForm(),
          ),
        ),
      ],
      children: [
        const AlertsHint(),
        LoadView(
          queries: [reminders],
          builder: (context) {
            final sorted = [...reminders.data!]
              ..sort(
                (a, b) =>
                    TimeText.minutesOf(a.time) - TimeText.minutesOf(b.time),
              );
            if (sorted.isEmpty) {
              return const AppEmptyState(
                icon: Icons.event_repeat_outlined,
                title: 'No reminders',
                message: 'Add one with the + button.',
              );
            }
            return Column(
              spacing: AppSpace.md,
              children: [
                for (final reminder in sorted)
                  ReminderCard(key: ValueKey(reminder.id), reminder: reminder),
              ],
            );
          },
        ),
      ],
    );
  }
}
