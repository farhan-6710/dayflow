import 'package:dayflow/features/my_calendar/calendar_day_cell.dart';
import 'package:dayflow/features/my_calendar/calendar_month.dart';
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
        for (final week in weeksOf(month))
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
