import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/reminders/banner_info_row.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/page/page_banner.dart';
import 'package:material_ui/material_ui.dart';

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
          final alerts = nextAlerts(reminders.data ?? const [], now);
          final today = alerts
              .where((alert) => DateUtils.isSameDay(alert.time, now))
              .length;
          final next = alerts.firstOrNull?.reminder;
          final hasLoaded = reminders.data != null;
          return Column(
            spacing: AppSpace.lg,
            children: [
              BannerTitle(
                title: 'Reminders',
                summary: hasLoaded ? _summary(today) : '',
              ),
              if (next != null)
                BannerInfoRow(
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

  /// How many alerts are left [today].
  static String _summary(int today) {
    if (today == 0) return 'No more alerts today';
    if (today == 1) return '1 more alert today';
    return '$today more alerts today';
  }
}
