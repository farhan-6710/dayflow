import 'package:dayflow/models/task.dart';

/// Dummy calendar tasks around today, one in every status. Some are for a
/// client of `dummy_clients.dart`.
abstract final class DummyTasks {
  static List<Task> build(DateTime now) {
    Task task(
      String id,
      String title,
      int inDays,
      String start,
      TaskStatus status, [
      String? clientId,
    ]) => Task(
      id: id,
      title: title,
      date: DateTime(now.year, now.month, now.day + inDays),
      start: start,
      status: status,
      clientId: clientId,
    );
    return [
      task(
        't1',
        'Send invoice to Eat Rite',
        -35,
        '9:30 AM',
        TaskStatus.done,
        'c2',
      ),
      task('t2', 'Call Mantoor sales team', -3, '2:00 PM', TaskStatus.missed),
      task('t3', 'Back up laptop', -2, '8:00 PM', TaskStatus.done),
      task('t4', 'Write project notes', -1, '4:00 PM', TaskStatus.inProgress),
      task('t5', 'Plan tomorrow', 0, '8:00 AM', TaskStatus.done),
      task('t6', 'Reply to client emails', 0, '9:30 PM', TaskStatus.todo, 'c2'),
      task(
        't7',
        'Review Saptagiri homepage',
        1,
        '11:00 AM',
        TaskStatus.todo,
        'c3',
      ),
    ];
  }
}
