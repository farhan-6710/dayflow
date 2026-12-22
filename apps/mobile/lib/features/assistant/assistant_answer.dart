import 'package:dayflow/features/assistant/tools/assistant_tools.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/assistant_service.dart';
import 'package:material_ui/material_ui.dart';

/// Tool rounds allowed for one question before giving up.
const _maxSteps = 6;

/// Older turns are dropped, so a long chat stays within the server's limit.
const _maxHistory = 30;

/// Asks until Flowy answers in words, and runs each tool it names in between.
/// [onTools] says a tool is running. Returns the whole conversation, or null
/// when [isStopped].
Future<List<Json>?> answerQuestion(
  List<Json> contents,
  Json context, {
  required void Function(String text) onText,
  required VoidCallback onTools,
  required bool Function() isStopped,
}) async {
  for (var step = 0; step < _maxSteps; step++) {
    final reply = await askAssistant(
      contents,
      context,
      onText: onText,
      isStopped: isStopped,
    );
    if (reply == null) return null;
    contents = [...contents, reply];
    final calls = [
      for (final part in (reply['parts'] as List).cast<Json>())
        if (part['functionCall'] != null) part['functionCall'] as Json,
    ];
    if (calls.isEmpty) return contents;
    onTools();
    final answers = await Future.wait(calls.map(answerToolCall));
    if (isStopped()) return null;
    contents = [
      ...contents,
      {'role': 'user', 'parts': answers},
    ];
  }
  throw const ApiException(
    'That took too many steps. Try a more specific question.',
  );
}

/// What the user asked, as Gemini wants it.
Json userTurn(String question) => {
  'role': 'user',
  'parts': [
    {'text': question},
  ],
};

/// Drops the oldest turns of [history], starting again at a plain question,
/// never in the middle of a tool's answer.
List<Json> trimHistory(List<Json> history) {
  if (history.length <= _maxHistory) return history;
  for (var i = history.length - _maxHistory; i < history.length; i++) {
    final parts = (history[i]['parts'] as List).cast<Json>();
    final isQuestion = history[i]['role'] == 'user';
    if (isQuestion && parts.any((p) => p['text'] != null)) {
      return history.sublist(i);
    }
  }
  return history;
}
