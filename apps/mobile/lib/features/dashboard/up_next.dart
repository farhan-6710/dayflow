import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/widgets/banner_line.dart';

/// The next task or reminder of today, in one line on the banner.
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
        final isLoaded = tasks != null && reminders != null;
        final next = isLoaded ? upNext(tasks, reminders, now) : null;
        return BannerLine(
          label: 'Up next',
          text: next?.title ?? (isLoaded ? 'Nothing more today' : ''),
          time: next?.time ?? '',
        );
      },
    );
  }
}
