import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/services/api_answer.dart';

// Each tool gets the model's arguments and returns plain data, as on web
// (`assistantToolHelpers.js`). Links are web addresses: the model writes them,
// and the app opens its own page for them (`openAssistantLink`).

/// Most rows a tool returns. `total` still counts them all.
const maxResults = 10;

/// A trimmed text argument, or null when it is missing or blank.
String? textArg(Json args, String key) {
  final value = args[key];
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
}

/// Whether every word of [query] is in [text]. No query matches everything.
bool matchesQuery(String text, String? query) {
  if (query == null) return true;
  final lower = text.toLowerCase();
  return query
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .every(lower.contains);
}

String calendarLink(String? date) {
  final calendar = AppTab.calendar.webPath;
  return date == null ? calendar : '$calendar?date=$date';
}

/// What the model needs of a task, with a link to its day.
Json describeTask(Json task) {
  final date = task['due_date'] as String?;
  final time = task['due_time'] as String?;
  return {
    'title': task['title'],
    'status': task['status'],
    'priority': task['priority'],
    'due': date == null ? null : [date, ?time].join(' '),
    'link': calendarLink(date),
  };
}
