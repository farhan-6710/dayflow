import 'dart:convert';

import 'package:dayflow/services/api_answer.dart';
import 'package:http/http.dart' as http;

/// The server's Flowy, without Gemini: it streams JSON lines as
/// `assistantController.js` does. "pending" asks for a tool first, "fail"
/// fails, "key" answers as without an API key, anything else gets a short hello.
http.Response fakeAssistant(Json body) {
  final contents = (body['contents'] as List).cast<Json>();
  final last = (contents.last['parts'] as List).cast<Json>();
  http.Response stream(List<Json> events) =>
      http.Response(events.map(jsonEncode).join('\n'), 200);
  Json done(Json part) => {
    'type': 'done',
    'content': {
      'role': 'model',
      'parts': [part],
    },
  };
  if (last.first['functionResponse'] case final Json answer) {
    final total = (answer['response'] as Json)['total'];
    const end =
        '- Send invoice to Eat Rite\n\nSee [the calendar](/workspace/my-calendar).';
    return stream([
      {'type': 'text', 'text': 'You have **$total open tasks**:\n'},
      {'type': 'text', 'text': end},
      done({'text': 'You have $total open tasks.'}),
    ]);
  }
  final question = last.first['text'] as String;
  if (question.contains('fail')) {
    return stream([
      {'type': 'error', 'error': 'Flowy is resting.'},
    ]);
  }
  if (question.contains('key')) {
    const text =
        'To use the assistant, add your Gemini API key in [Settings](/workspace/settings).';
    return stream([
      {'type': 'text', 'text': text},
      done({'text': text}),
    ]);
  }
  if (question.contains('pending')) {
    return stream([
      done({
        'functionCall': {
          'name': 'get_tasks',
          'args': {'status': 'open'},
        },
      }),
    ]);
  }
  return stream([
    {'type': 'text', 'text': 'Hello! '},
    {'type': 'text', 'text': 'How can I help?'},
    done({'text': 'Hello! How can I help?'}),
  ]);
}
