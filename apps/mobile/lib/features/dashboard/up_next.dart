import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/features/dashboard/up_next_empty.dart';
import 'package:dayflow/features/dashboard/up_next_stack.dart';

/// The tasks and reminders still to come today, as a stack of cards.
class UpNext extends StatelessWidget {
  const UpNext({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([data.tasks, data.reminders]),
      builder: (context, _) {
        final tasks = data.tasks.data;
        final reminders = data.reminders.data;
        if (tasks == null || reminders == null) return const UpNextEmpty('');
        final items = comingToday(tasks, reminders, now);
        return items.isEmpty
            ? UpNextEmpty(
                tasks.isEmpty && reminders.isEmpty
                    ? 'Your day shows up here'
                    : 'Nothing more today',
              )
            : UpNextStack(items: items, now: now);
      },
    );
  }
}
