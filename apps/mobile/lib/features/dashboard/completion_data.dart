import 'package:dayflow/models/task.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// Tasks completed per day in one month and in the month before, for the chart.
/// Uses each task's due day, since tasks have no completed-at time.
/// For the month in progress, the totals compare the same days of both months.
class CompletionData {
  const CompletionData({
    required this.month,
    required this.completed,
    required this.previous,
    required this.countedDays,
  });

  factory CompletionData.fromTasks(
    List<Task> tasks,
    DateTime month,
    DateTime now,
  ) {
    final previousMonth = DateTime(month.year, month.month - 1);
    final completed = _doneByDay(tasks, month);
    final isCurrentMonth = month.year == now.year && month.month == now.month;
    return CompletionData(
      month: month,
      completed: completed,
      previous: _doneByDay(tasks, previousMonth),
      countedDays: isCurrentMonth ? now.day : completed.length,
    );
  }

  /// The first day of the chosen month.
  final DateTime month;
  final List<double> completed;
  final List<double> previous;

  /// How many days from the 1st the totals add up.
  final int countedDays;

  int get completedTotal => _sum(completed.take(countedDays));
  int get previousTotal => _sum(previous.take(countedDays));

  /// Percent change against the previous month; null when there is nothing to compare.
  int? get changePercent => previousTotal == 0
      ? null
      : ((completedTotal - previousTotal) * 100 / previousTotal).round();

  /// The y-axis top: the busiest day rounded up to an even number, at least 4.
  double get maxValue {
    final highest = [
      ...completed,
      ...previous,
      4.0,
    ].reduce((a, b) => a > b ? a : b);
    return (highest / 2).ceil() * 2.0;
  }

  /// "Nov 1", "Nov 8", ... along the x-axis.
  List<String> get dayLabels => [
    for (final day in [1, 8, 15, 22, 29])
      DateFormatters.monthDay(DateTime(month.year, month.month, day)),
  ];

  static int _sum(Iterable<double> values) =>
      values.fold(0, (total, value) => total + value.round());

  static List<double> _doneByDay(List<Task> tasks, DateTime month) {
    final days = DateTime(month.year, month.month + 1, 0).day;
    final counts = List<double>.filled(days, 0);
    for (final task in tasks) {
      final date = task.date;
      if (date == null || task.status != TaskStatus.done) continue;
      if (date.year == month.year && date.month == month.month) {
        counts[date.day - 1]++;
      }
    }
    return counts;
  }
}
