import 'package:dayflow/features/assistant/tools/assistant_tool_helpers.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// A task without a day comes after every other one.
String _dueOf(Json task) => task['due_date'] as String? ?? '9999';

/// Not completed, with a due date before [day].
bool _isOverdue(Json task, String day) =>
    task['status'] != 'done' && _dueOf(task).compareTo(day) < 0;

/// "open" and "overdue" are worked out, as on Home. The others are the saved
/// status.
bool _hasStatus(Json task, String? status) => switch (status) {
  null => true,
  'open' => task['status'] != 'done',
  'overdue' => _isOverdue(task, DateFormatters.isoDate(DateTime.now())),
  _ => task['status'] == status,
};

/// Tasks by status, due dates and words in the title, by due date.
Future<Json> getTasks(Json args) async {
  final status = textArg(args, 'status');
  final from = textArg(args, 'from');
  final to = textArg(args, 'to');
  final query = textArg(args, 'query');
  final rows = await api.getList('/tasks');
  final tasks = rows.where((task) {
    final due = task['due_date'] as String?;
    if (!_hasStatus(task, status)) return false;
    if (from != null && (due ?? '').compareTo(from) < 0) return false;
    if (to != null && _dueOf(task).compareTo(to) > 0) return false;
    return matchesQuery('${task['title']}', query);
  }).toList();
  tasks.sort((a, b) => _dueOf(a).compareTo(_dueOf(b)));
  return {
    'tasks': [for (final task in tasks.take(maxResults)) describeTask(task)],
    'total': tasks.length,
  };
}

/// One day: its tasks, and how many open ones are overdue.
Future<Json> getSchedule(Json args) async {
  final day = DateTime.tryParse(textArg(args, 'date') ?? '') ?? DateTime.now();
  final date = DateFormatters.isoDate(day);
  final tasks = await api.getList('/tasks');
  final overdue = tasks.where((task) => _isOverdue(task, date));
  return {
    'date': date,
    'weekday': DateFormatters.weekdayNames[day.weekday - 1],
    'calendar_link': calendarLink(date),
    'tasks_due': [
      for (final task in tasks)
        if (task['due_date'] == date) describeTask(task),
    ],
    'overdue_open_tasks': overdue.length,
  };
}

/// The to-do list on Home.
Future<Json> getTodos(Json args) async {
  final status = textArg(args, 'status');
  final todos = [
    for (final todo in await api.getList('/todos'))
      if (status == null || todo['status'] == status) todo,
  ];
  return {
    'todos': [
      for (final todo in todos.take(maxResults))
        {'title': todo['title'], 'status': todo['status']},
    ],
    'total': todos.length,
    'link': '/workspace/dashboard',
  };
}

/// The reminders: when each rings next, and its days or its one date.
Future<Json> getReminders(Json _) async {
  final now = DateTime.now();
  final rows = await api.getList('/reminders');
  final reminders = sortedByNext(rows.map(Reminder.fromJson).toList(), now);
  return {
    'reminders': [
      for (final reminder in reminders.take(maxResults))
        _describeReminder(reminder, now),
    ],
    'total': reminders.length,
    'link': '/workspace/reminders',
  };
}

/// Its repeat days, or its one date. The other of the two is null.
Json _describeReminder(Reminder reminder, DateTime now) {
  final date = reminder.remindOn;
  final days = [
    for (final (index, isOn) in reminder.days.indexed)
      if (isOn) DateFormatters.weekdayNames[index],
  ];
  return {
    'title': reminder.title,
    'time': reminder.time,
    'when': nextReminderLabel(reminder, now),
    'repeats_on': date == null ? days : null,
    'date': date == null ? null : DateFormatters.isoDate(date),
  };
}
