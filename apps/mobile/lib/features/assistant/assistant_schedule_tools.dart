import 'package:dayflow/features/assistant/assistant_tool_helpers.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/utils/date_formatters.dart';

const _open = {'todo', 'in_progress'};

/// Tasks by status, due dates and words in the title, by due date.
Future<Json> getTasks(Json args) async {
  final status = textArg(args, 'status');
  final from = textArg(args, 'from');
  final to = textArg(args, 'to');
  final query = textArg(args, 'query');
  final tasks =
      [
        for (final task in await api.getList('/tasks'))
          if ((status == 'open'
                  ? _open.contains(task['status'])
                  : status == null || task['status'] == status) &&
              (from == null ||
                  '${task['due_date'] ?? ''}'.compareTo(from) >= 0) &&
              (to == null ||
                  '${task['due_date'] ?? '9999'}'.compareTo(to) <= 0) &&
              matchesQuery('${task['title']}', query))
            task,
      ]..sort(
        (a, b) => '${a['due_date'] ?? '9999'}'.compareTo(
          '${b['due_date'] ?? '9999'}',
        ),
      );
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
  return {
    'date': date,
    'weekday': DateFormatters.weekdayNames[day.weekday - 1],
    'calendar_link': calendarLink(date),
    'tasks_due': [
      for (final task in tasks)
        if (task['due_date'] == date) describeTask(task),
    ],
    'overdue_open_tasks': tasks
        .where(
          (task) =>
              task['due_date'] != null &&
              '${task['due_date']}'.compareTo(date) < 0 &&
              _open.contains(task['status']),
        )
        .length,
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
  final reminders = (await api.getList('/reminders')).map(Reminder.fromJson);
  return {
    'reminders': [
      for (final reminder in sortedByNext([...reminders], now).take(maxResults))
        {
          'title': reminder.title,
          'time': reminder.time,
          'when': nextReminderLabel(reminder, now),
          'repeats_on': reminder.remindOn == null
              ? [
                  for (final (i, isOn) in reminder.days.indexed)
                    if (isOn) DateFormatters.weekdayNames[i],
                ]
              : null,
          'date': reminder.remindOn == null
              ? null
              : DateFormatters.isoDate(reminder.remindOn!),
        },
    ],
    'total': reminders.length,
    'link': '/workspace/reminders',
  };
}
