import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/my_calendar/calendar_month.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/page/page_banner.dart';
import 'package:material_ui/material_ui.dart';

/// The banner of My Calendar: the month that shows, how much of it is done, and
/// arrows to the months around it.
class MonthBanner extends StatelessWidget {
  const MonthBanner({
    super.key,
    required this.month,
    required this.loaded,
    required this.onMove,
  });

  final DateTime month;

  /// Still the month before while [month] loads.
  final Query<CalendarMonth> loaded;

  /// Called with how many months to go: -1 or 1.
  final ValueChanged<int> onMove;

  String _summary(CalendarMonth? loaded) {
    if (loaded == null || loaded.month != month) return '';
    final ofMonth = loaded.tasks.where(
      (task) =>
          task.date?.year == month.year && task.date?.month == month.month,
    );
    if (ofMonth.isEmpty) return 'Nothing planned this month';
    final done = ofMonth.where((task) => task.status == TaskStatus.done).length;
    return '$done of ${ofMonth.length} tasks done';
  }

  @override
  Widget build(BuildContext context) {
    return PageBanner(
      child: ListenableBuilder(
        listenable: loaded,
        builder: (context, _) => BannerTitle(
          title: DateFormatters.monthYear(month),
          summary: _summary(loaded.data),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconButton(
                icon: Icons.chevron_left_rounded,
                size: 28,
                label: 'Previous month',
                onPressed: () => onMove(-1),
              ),
              AppIconButton(
                icon: Icons.chevron_right_rounded,
                size: 28,
                label: 'Next month',
                onPressed: () => onMove(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
