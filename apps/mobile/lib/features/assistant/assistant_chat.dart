import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/assistant/assistant_loop.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/features/assistant/assistant_history.dart';

/// What Flowy is doing: waiting, thinking (the model or a tool), or typing.
enum AssistantStatus { idle, thinking, streaming }

typedef AssistantMessage = ({String id, bool isUser, String text});

/// The chat with Flowy and its tool loop, as on web (`useAssistant`): ask,
/// show the answer as it arrives, run the tools it names, and ask again until
/// it answers. It lasts until sign-out or "New chat".
class AssistantChat extends ChangeNotifier {
  List<AssistantMessage> messages = const [];
  AssistantStatus status = AssistantStatus.idle;
  String? error;

  /// The reply that is typing now.
  String? liveId;

  List<Json> _history = const [];
  String? _lastQuestion;
  int _run = 0;
  int _ids = 0;

  bool get isBusy => status != AssistantStatus.idle;

  Future<void> ask(String question, Json context) async {
    final text = question.trim();
    if (text.isEmpty || isBusy) return;
    _lastQuestion = text;
    messages = [...messages, (id: '${_ids++}', isUser: true, text: text)];
    await _answer(text, context);
  }

  /// Asks the last question again, after an error.
  Future<void> retry(Json context) async {
    final question = _lastQuestion;
    if (question != null && !isBusy) await _answer(question, context);
  }

  /// Stops listening. What has arrived stays on screen.
  void stop() {
    _run++;
    _finish();
  }

  void reset() {
    _run++;
    messages = const [];
    _history = const [];
    _lastQuestion = null;
    error = null;
    _finish();
  }

  Future<void> _answer(String question, Json context) async {
    final run = ++_run;
    final replyId = '${_ids++}';
    var shown = '';
    var isNewStep = false;
    // Each piece joins the reply; a step after a tool starts a new paragraph
    void show(String piece) {
      if (run != _run) return;
      shown = '$shown${isNewStep && shown.isNotEmpty ? '\n\n' : ''}$piece';
      isNewStep = false;
      final reply = (id: replyId, isUser: false, text: shown);
      final known = messages.any((m) => m.id == replyId);
      messages = known
          ? [for (final m in messages) m.id == replyId ? reply : m]
          : [...messages, reply];
      liveId = replyId;
      status = AssistantStatus.streaming;
      notifyListeners();
    }

    error = null;
    status = AssistantStatus.thinking;
    notifyListeners();
    final question0 = {
      'role': 'user',
      'parts': [
        {'text': question},
      ],
    };
    try {
      final done = await answerQuestion(
        trimHistory([..._history, question0]),
        context,
        onText: show,
        isStopped: () => run != _run,
        onTools: () {
          isNewStep = true;
          status = AssistantStatus.thinking;
          notifyListeners();
        },
      );
      if (done == null) return;
      _history = done;
      if (shown.isEmpty) show("I couldn't find an answer to that.");
    } catch (e) {
      if (run == _run) error = errorMessage(e);
    } finally {
      if (run == _run) _finish();
    }
  }

  void _finish() {
    status = AssistantStatus.idle;
    liveId = null;
    notifyListeners();
  }
}
