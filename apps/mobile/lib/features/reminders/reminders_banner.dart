import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/banner_line.dart';
import 'package:dayflow/widgets/page_banner.dart';

/// The banner of Reminders: how many still alert today, and the next one.
class RemindersBanner extends StatelessWidget {
  const RemindersBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final reminders = AppDataScope.of(context).reminders;
    return PageBanner(
      child: ListenableBuilder(
        listenable: reminders,
        builder: (context, _) {
          final now = DateTime.now();
          final all = reminders.data;
          final alerts = nextAlerts(all ?? const [], now);
          final today = alerts
              .where((alert) => DateFormatters.sameDay(alert.$2, now))
              .length;
          final next = alerts.firstOrNull?.$1;
          return Column(
            spacing: AppSpace.lg,
            children: [
              BannerTitle(
                title: 'Reminders',
                summary: all == null
                    ? ''
                    : today == 0
                    ? 'No more alerts today'
                    : '$today more ${today == 1 ? 'alert' : 'alerts'} today',
              ),
              if (next != null)
                BannerLine(
                  label: 'Next',
                  text: next.title,
                  time: nextReminderTime(next, now),
                ),
            ],
          );
        },
      ),
    );
  }
}
