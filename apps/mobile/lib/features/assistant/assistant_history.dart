import 'package:dayflow/services/api_client.dart';

/// Older turns are dropped, so a long chat stays within the server's limit.
const _maxHistory = 30;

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
