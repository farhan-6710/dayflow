import 'package:dayflow/models/task.dart';

/// The tasks that Home and the menu show, and how many there are.
class HomeTasks {
  const HomeTasks({
    required this.day,
    required this.total,
    required this.today,
    required this.overdue,
    required this.totalOverdue,
    required this.upcoming,
    required this.totalUpcoming,
  });

  factory HomeTasks.fromJson(DateTime day, Map<String, dynamic> json) {
    List<Task> tasks(String key) => [
      for (final row in json[key] as List<dynamic>)
        Task.fromJson(row as Map<String, dynamic>),
    ];
    return HomeTasks(
      day: day,
      total: json['total_tasks'] as int,
      today: tasks('today_tasks'),
      overdue: tasks('overdue_tasks'),
      totalOverdue: json['total_overdue_tasks'] as int,
      upcoming: tasks('upcoming_tasks'),
      totalUpcoming: json['total_upcoming_tasks'] as int,
    );
  }

  /// The day that was "today" when this loaded.
  final DateTime day;

  /// All tasks of the user, on any day and in any status.
  final int total;

  /// Every task of today, also the completed ones.
  final List<Task> today;

  /// The open tasks from before today, the latest first. Only the first few:
  /// [totalOverdue] counts them all.
  final List<Task> overdue;
  final int totalOverdue;

  /// The open tasks after today, the nearest day first. Only the first few:
  /// [totalUpcoming] counts them all.
  final List<Task> upcoming;
  final int totalUpcoming;
}
