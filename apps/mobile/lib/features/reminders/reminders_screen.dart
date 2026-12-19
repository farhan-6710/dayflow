import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/reminders/reminder_form.dart';
import 'package:dayflow/features/reminders/reminder_row.dart';
import 'package:dayflow/features/reminders/reminders_banner.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/alerts_hint.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/page_scaffold.dart';
import 'package:dayflow/widgets/section_card.dart';
import 'package:dayflow/widgets/section_empty.dart';

/// Reminders: every one of them, earliest time first, as on web.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reminders = AppDataScope.of(context).reminders;
    return PageScaffold(
      onRefresh: reminders.load,
      banner: const RemindersBanner(),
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
            return SectionCard(
              art: AppAssets.remindersArt,
              title: 'Daily reminders',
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
