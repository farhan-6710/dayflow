import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/features/assistant/tools/assistant_tool_answers.dart';
import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/api_answer.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;

/// Tasks by status, due dates and words in the title, by due date. "open" is
/// everything not done, "overdue" is open and due before today.
Future<Json> getTasks(Json args) async {
  final found = await api.get(
    '/tasks/search',
    query: {
      'status': ?textArg(args, 'status'),
      'from': ?textArg(args, 'from'),
      'to': ?textArg(args, 'to'),
      'query': ?textArg(args, 'query'),
    },
  );
  final tasks = (found['tasks'] as List).cast<Json>();
  return {
    'tasks': tasks.map(describeTask).toList(),
    'total': found['total_tasks'],
  };
}

/// One day: its tasks, and how many open ones are due before it.
Future<Json> getSchedule(Json args) async {
  final day = DateTime.tryParse(textArg(args, 'date') ?? '') ?? DateTime.now();
  final date = DateFormatters.isoDate(day);
  // Overdue on that day, which can be another day than today
  final dayBefore = DateUtils.addDaysToDate(day, -1);
  final late = {'status': 'open', 'to': DateFormatters.isoDate(dayBefore)};
  // Both at the same time
  final (tasks, overdue) = await (
    api.getList('/tasks', query: {'from': date, 'to': date}),
    api.get('/tasks/search', query: late),
  ).wait;
  return {
    'date': date,
    'weekday': DateFormatters.weekdayNames[day.weekday - 1],
    'calendar_link': calendarLink(date),
    'tasks_due': tasks.map(describeTask).toList(),
    'overdue_open_tasks': overdue['total_tasks'],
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
    'link': AppTab.home.webPath,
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
    'link': AppTab.reminders.webPath,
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
