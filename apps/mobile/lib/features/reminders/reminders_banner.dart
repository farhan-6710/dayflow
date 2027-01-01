import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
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
                _BannerInfoRow(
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

/// One line on the banner in a tile in the colour of the page: an orange label,
/// what it is, and when.
class _BannerInfoRow extends StatelessWidget {
  const _BannerInfoRow({
    required this.label,
    required this.text,
    required this.time,
  });

  final String label;
  final String text;
  final String time;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = AppTextStyles.body.copyWith(color: palette.foreground);
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        spacing: AppSpace.sm,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(color: palette.brandText),
          ),
          Expanded(
            child: Text(text, overflow: TextOverflow.ellipsis, style: style),
          ),
          Text(time, style: style),
        ],
      ),
    );
  }
}
