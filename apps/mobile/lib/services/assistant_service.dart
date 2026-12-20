import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:dayflow/constants/app_urls.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/read_answer.dart';

const _unavailable = 'The assistant is unavailable right now.';

/// Asks Flowy for one turn, through our server (`POST /assistant`). The answer
/// arrives as JSON lines: pieces of `text`, then `done` with the whole turn,
/// or an `error`. [onText] gets each piece at once. Returns the whole turn, or
/// null when [isStopped]: the rest of the answer is then ignored.
Future<Json?> askAssistant(
  List<Json> contents,
  Json context, {
  required void Function(String text) onText,
  required bool Function() isStopped,
}) async {
  final token = await api.freshToken();
  final request = http.Request('POST', Uri.parse('${AppUrls.api}/assistant'))
    ..headers['Content-Type'] = 'application/json'
    ..body = jsonEncode({'contents': contents, 'context': context});
  if (token != null) request.headers['Authorization'] = 'Bearer $token';
  final http.StreamedResponse answer;
  try {
    answer = await api.client.send(request);
  } catch (_) {
    throw const ApiException(
      "Couldn't reach the server. Check your connection and try again.",
    );
  }
  // A refused question answers with plain JSON
  if (answer.statusCode >= 400) {
    readAnswer(await http.Response.fromStream(answer));
  }
  final lines = answer.stream
      .transform(utf8.decoder)
      .transform(const LineSplitter());
  Json? turn;
  String? failure;
  // Read to the end, as on web: leaving early waits for the connection to close
  await for (final line in lines) {
    if (isStopped() || line.trim().isEmpty) continue;
    final event = jsonDecode(line) as Json;
    switch (event['type']) {
      case 'text':
        onText(event['text'] as String);
      case 'done':
        turn = event['content'] as Json;
      case 'error':
        failure = event['error'] as String? ?? _unavailable;
    }
  }
  if (isStopped()) return null;
  if (failure != null || turn == null) {
    throw ApiException(failure ?? _unavailable);
  }
  return turn;
}
