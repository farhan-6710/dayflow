import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/assistant/assistant_button.dart';
import 'package:dayflow/features/reminders/alerts_hint.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/features/reminders/reminder_row.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/features/reminders/reminders_banner.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/cards/section_empty.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page/page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// Reminders: every one of them, the next to ring first, as on web.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reminders = AppDataScope.of(context).reminders;
    return PageScaffold(
      onRefresh: reminders.load,
      banner: const RemindersBanner(),
      actions: const [AssistantButton()],
      children: [
        const AlertsHint(),
        LoadView(
          queries: [reminders],
          builder: (context) {
            final sorted = sortedByNext(reminders.data!, DateTime.now());
            return SectionCard(
              title: 'Your reminders',
              summary: 'They alert you even when the app is closed',
              trailing: AppAddButton(
                label: 'New reminder',
                onPressed: () => showFormSheet(
                  context,
                  title: 'New reminder',
                  form: const ReminderForm(),
                ),
              ),
              children: [
                if (sorted.isEmpty)
                  const SectionEmpty(
                    'No reminders yet. Add one with the + button.',
                  ),
                for (final reminder in sorted) ...[
                  const Divider(),
                  ReminderRow(key: ValueKey(reminder.id), reminder: reminder),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
