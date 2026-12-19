import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// The next task or reminder of today, in one line.
class UpNext extends StatelessWidget {
  const UpNext({super.key, required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final data = AppDataScope.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: palette.foreground.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: ListenableBuilder(
        listenable: Listenable.merge([data.tasks, data.reminders]),
        builder: (context, _) {
          final tasks = data.tasks.data;
          final reminders = data.reminders.data;
          final isLoaded = tasks != null && reminders != null;
          final next = isLoaded ? upNext(tasks, reminders, now) : null;
          final text = AppTextStyles.body.copyWith(color: palette.foreground);
          return Row(
            spacing: AppSpace.sm,
            children: [
              Text(
                'Up next',
                style: AppTextStyles.bodySmall.copyWith(
                  color: palette.chartAccent,
                ),
              ),
              Expanded(
                child: Text(
                  next?.title ?? (isLoaded ? 'Nothing more today' : ''),
                  overflow: TextOverflow.ellipsis,
                  style: text,
                ),
              ),
              if (next != null) Text(next.time, style: text),
            ],
          );
        },
      ),
    );
  }
}
