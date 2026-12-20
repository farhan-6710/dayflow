import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/assistant/assistant_tools.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/assistant_service.dart';

/// Tool rounds allowed for one question before giving up.
const _maxSteps = 6;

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
        if (part['functionCall'] case final Json call) call,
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
