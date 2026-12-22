import 'package:dayflow/features/assistant/tools/assistant_record_tools.dart';
import 'package:dayflow/features/assistant/tools/assistant_schedule_tools.dart';
import 'package:dayflow/services/api_client.dart';

/// The data tools Flowy can ask for. The phone runs them with the user's own
/// login, so the server decides what they may see. Their names match
/// `server/assistant/tools.js`.
const _tools = <String, Future<Json> Function(Json)>{
  'find_projects': findProjects,
  'find_clients': findClients,
  'get_tasks': getTasks,
  'get_schedule': getSchedule,
  'get_todos': getTodos,
  'search_notes': searchNotes,
  'get_reminders': getReminders,
};

/// The answer to one of Flowy's tool calls, as the next question carries it.
Future<Json> answerToolCall(Json call) async => {
  'functionResponse': {
    'id': call['id'],
    'name': call['name'] ?? '',
    'response': await runAssistantTool(
      call['name'] as String? ?? '',
      call['args'] as Json? ?? const {},
    ),
  },
};

/// Never throws: a failure is an answer Flowy can explain.
Future<Json> runAssistantTool(String name, Json args) async {
  final tool = _tools[name];
  if (tool == null) return {'error': 'Unknown tool $name.'};
  try {
    return await tool(args);
  } catch (e) {
    return {'error': errorMessage(e)};
  }
}
