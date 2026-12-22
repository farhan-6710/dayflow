import 'package:dayflow/features/my_calendar/calendar_day_cell.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:material_ui/material_ui.dart';

/// Weekday names, then one row per week. Days outside the month are dimmed
/// and cannot be selected.
class MonthCalendarGrid extends StatelessWidget {
  const MonthCalendarGrid({
    super.key,
    required this.month,
    required this.selected,
    required this.statuses,
    required this.onSelect,
  });

  /// Task and activity statuses per day, from `statusesByDay`.
  final Map<DateTime, List<TaskStatus>> statuses;

  final DateTime month;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  /// Whole weeks covering the month, Sunday first.
  List<List<DateTime>> _weeks() {
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    // The days before the first one in its week. Sunday is 7, so 0 here
    final before = DateTime(month.year, month.month).weekday % 7;
    final count = ((before + days) / 7).ceil();
    // Day 0 and below, and above the last one, are of the months around it
    DateTime dayAt(int week, int weekday) =>
        DateTime(month.year, month.month, 1 - before + week * 7 + weekday);
    return [
      for (var week = 0; week < count; week++)
        [for (var weekday = 0; weekday < 7; weekday++) dayAt(week, weekday)],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Row(
          children: [
            for (final name in DateFormatters.weekdays)
              Expanded(
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: palette.foreground,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        for (final week in _weeks())
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xs),
            child: Row(
              children: [
                for (final date in week)
                  Expanded(
                    child: CalendarDayCell(
                      day: date.day,
                      statuses: statuses[date] ?? const [],
                      inMonth: date.month == month.month,
                      selected: DateUtils.isSameDay(date, selected),
                      onTap: () => onSelect(date),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
