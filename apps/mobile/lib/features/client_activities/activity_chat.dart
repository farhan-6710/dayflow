import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/client_activities/chat_message_list.dart';
import 'package:dayflow/features/client_activities/message_composer.dart';
import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/services/chat_service.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// The live chat of a project between the freelancer and the client.
class ActivityChat extends StatefulWidget {
  const ActivityChat({
    super.key,
    required this.projectId,
    required this.canEdit,
  });

  final String projectId;
  final bool canEdit;

  @override
  State<ActivityChat> createState() => _ActivityChatState();
}

class _ActivityChatState extends State<ActivityChat> {
  late final _messages = Query(() => getMessages(widget.projectId));
  late final void Function() _closeConnection;

  /// The message being edited, or null when writing a new one.
  ActivityMessage? _editing;

  @override
  void initState() {
    super.initState();
    _messages.load();
    // Loads again when a lost connection is back, for what happened in between
    _closeConnection = AppDataScope.of(context).openChat(
      onConnect: _messages.load,
      onMessage: (message) {
        if (message.projectId == widget.projectId) _show(message);
      },
      onDeleted: _hide,
    );
  }

  @override
  void dispose() {
    _closeConnection();
    _messages.dispose();
    super.dispose();
  }

  /// Adds a message, or replaces its older version.
  void _show(ActivityMessage message) {
    final known = _messages.data;
    if (known != null) _messages.setData(withMessage(known, message));
  }

  void _hide(String id) {
    final rest = _messages.data?.where((message) => message.id != id).toList();
    if (rest != null) _messages.setData(rest);
  }

  /// Sends a new message, or saves the one being edited.
  Future<bool> _send(String text) async {
    final editing = _editing;
    final sent = await saveWithToast(context, () async {
      _show(
        await (editing == null
            ? createMessage(widget.projectId, text)
            : updateMessage(editing.id, text)),
      );
    });
    if (sent && mounted) setState(() => _editing = null);
    return sent;
  }

  /// Choosing the same emoji again takes it back.
  Future<void> _react(ActivityMessage message, String emoji) =>
      saveWithToast(context, () async {
        final next = message.myReaction == emoji ? null : emoji;
        _show(await reactToMessage(message.id, next));
      });

  Future<void> _delete(ActivityMessage message) async {
    final save = saveWithToast(context, () => deleteMessage(message.id));
    if (!await save || !mounted) return;
    _hide(message.id);
    if (_editing?.id == message.id) setState(() => _editing = null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LoadView(
          queries: [_messages],
          builder: (context) => ChatMessageList(
            messages: _messages.data!,
            canEdit: widget.canEdit,
            onReact: _react,
            onEdit: (message) => setState(() => _editing = message),
            onDelete: _delete,
          ),
        ),
        if (widget.canEdit)
          MessageComposer(
            // A new key refills the field when editing starts or ends
            key: ValueKey(_editing?.id),
            initialText: _editing?.body ?? '',
            isEditing: _editing != null,
            onSend: _send,
            onCancel: () => setState(() => _editing = null),
          ),
      ],
    );
  }
}
