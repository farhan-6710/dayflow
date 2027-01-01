import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/dashboard/coming_today.dart';
import 'package:dayflow/features/dashboard/up_next_stack.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/cards/app_card.dart';
import 'package:material_ui/material_ui.dart';

/// The tasks and reminders still to come today, as a stack of cards.
class UpNext extends StatelessWidget {
  const UpNext({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([data.homeTasks, data.reminders]),
      builder: (context, _) {
        final tasks = data.homeTasks.data;
        final reminders = data.reminders.data;
        if (tasks == null || reminders == null) return const _UpNextEmpty('');
        final items = comingToday(tasks.today, reminders, now);
        if (items.isNotEmpty) return UpNextStack(items: items, now: now);
        final isFirst = tasks.total == 0 && reminders.isEmpty;
        return _UpNextEmpty(
          isFirst ? 'Your day shows up here' : 'Nothing more today',
        );
      },
    );
  }
}

/// The card when nothing is left for today, or nothing has loaded yet.
class _UpNextEmpty extends StatelessWidget {
  const _UpNextEmpty(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Up next today',
              style: AppTextStyles.caption.copyWith(color: palette.brandText),
            ),
            Text(
              text,
              style: AppTextStyles.cardTitle.copyWith(
                color: palette.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
