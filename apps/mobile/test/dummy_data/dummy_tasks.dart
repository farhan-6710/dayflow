import 'package:dayflow/models/task.dart';

/// Dummy calendar tasks around today, one in every status. Some are on a
/// project of `dummy_projects.dart`.
abstract final class DummyTasks {
  static List<Task> build(DateTime now) {
    Task task(
      String id,
      String title,
      int inDays,
      String start,
      TaskStatus status, [
      String? projectId,
    ]) => Task(
      id: id,
      title: title,
      date: DateTime(now.year, now.month, now.day + inDays),
      start: start,
      status: status,
      projectId: projectId,
    );
    return [
      task(
        't1',
        'Send invoice to Eat Rite',
        -35,
        '9:30 AM',
        TaskStatus.done,
        'p2',
      ),
      task('t2', 'Call Mantoor sales team', -3, '2:00 PM', TaskStatus.overdue),
      task('t3', 'Back up laptop', -2, '8:00 PM', TaskStatus.done),
      task('t4', 'Write project notes', -1, '4:00 PM', TaskStatus.inProgress),
      task('t5', 'Plan tomorrow', 0, '8:00 AM', TaskStatus.done),
      task('t6', 'Reply to client emails', 0, '9:30 PM', TaskStatus.todo, 'p2'),
      task(
        't7',
        'Review Saptagiri homepage',
        1,
        '11:00 AM',
        TaskStatus.todo,
        'p3',
      ),
    ];
  }
}
