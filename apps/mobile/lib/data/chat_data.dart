import 'package:flutter/foundation.dart';

import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/chat_service.dart';

/// The open chat of one project, oldest message first. Null until it loads.
/// Saves throw when they fail, so the screen can say so.
class ChatData extends ValueNotifier<List<ActivityMessage>?> {
  ChatData(this._service, {required this.projectId, required this.side})
    : super(null) {
    load();
    _stopListening = _service.listen(
      onConnect: load,
      onMessage: (message) {
        if (message.projectId == projectId) _show(message);
      },
      onDeleted: _hide,
    );
  }

  final ChatService _service;
  final String projectId;

  /// Who is writing here.
  final RaisedBy side;

  /// Whether the last load failed.
  final failed = ValueNotifier(false);

  late final void Function() _stopListening;
  bool _isClosed = false;

  Future<void> load() async {
    try {
      final messages = await _service.fetchFor(projectId);
      if (_isClosed) return;
      failed.value = false;
      value = messages;
    } catch (e) {
      debugPrint('Loading the chat failed: $e');
      if (!_isClosed) failed.value = true;
    }
  }

  Future<void> send(String text) async =>
      _show(await _service.send(projectId, side, text));

  Future<void> edit(ActivityMessage message, String text) async =>
      _show(await _service.edit(message.id, text));

  /// Choosing the same emoji again takes it back.
  Future<void> react(ActivityMessage message, String emoji) async {
    final next = message.reactionOf(side) == emoji ? null : emoji;
    _show(await _service.react(message.id, side, next));
  }

  Future<void> delete(ActivityMessage message) async {
    await _service.delete(message.id);
    _hide(message.id);
  }

  /// Adds a message, or replaces its older version. One can arrive twice:
  /// as the answer to a save and over the live connection.
  void _show(ActivityMessage message) {
    if (_isClosed) return;
    final known = value ?? const [];
    final isNew = known.every((item) => item.id != message.id);
    value = [
      for (final item in known) item.id == message.id ? message : item,
      if (isNew) message,
    ];
  }

  void _hide(String id) {
    if (_isClosed) return;
    value = value?.where((message) => message.id != id).toList();
  }

  @override
  void dispose() {
    _isClosed = true;
    _stopListening();
    failed.dispose();
    super.dispose();
  }
}
