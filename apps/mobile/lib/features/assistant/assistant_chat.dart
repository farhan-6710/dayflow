import 'package:dayflow/features/assistant/assistant_answer.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:material_ui/material_ui.dart';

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

  bool get isAnswering => status != AssistantStatus.idle;

  Future<void> ask(String question, Json context) async {
    final text = question.trim();
    if (text.isEmpty || isAnswering) return;
    _lastQuestion = text;
    messages = [...messages, (id: '${_ids++}', isUser: true, text: text)];
    await _answer(text, context);
  }

  /// Asks the last question again, after an error.
  Future<void> retry(Json context) async {
    final question = _lastQuestion;
    if (question != null && !isAnswering) await _answer(question, context);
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
    bool isStopped() => run != _run;
    final replyId = '${_ids++}';
    var shown = '';
    var isNewStep = false;
    // Each piece joins the reply; a step after a tool starts a new paragraph
    void show(String piece) {
      if (isStopped()) return;
      final gap = isNewStep && shown.isNotEmpty ? '\n\n' : '';
      shown = '$shown$gap$piece';
      isNewStep = false;
      _showReply(replyId, shown);
    }

    error = null;
    _think();
    try {
      final done = await answerQuestion(
        trimHistory([..._history, userTurn(question)]),
        context,
        onText: show,
        isStopped: isStopped,
        onTools: () {
          isNewStep = true;
          _think();
        },
      );
      if (done == null) return;
      _history = done;
      if (shown.isEmpty) show("I couldn't find an answer to that.");
    } catch (e) {
      if (!isStopped()) error = errorMessage(e);
    } finally {
      if (!isStopped()) _finish();
    }
  }

  void _think() {
    status = AssistantStatus.thinking;
    notifyListeners();
  }

  /// Starts the reply [id], or puts the longer [text] in it.
  void _showReply(String id, String text) {
    final reply = (id: id, isUser: false, text: text);
    if (messages.any((message) => message.id == id)) {
      messages = [for (final m in messages) m.id == id ? reply : m];
    } else {
      messages = [...messages, reply];
    }
    liveId = id;
    status = AssistantStatus.streaming;
    notifyListeners();
  }

  void _finish() {
    status = AssistantStatus.idle;
    liveId = null;
    notifyListeners();
  }
}
