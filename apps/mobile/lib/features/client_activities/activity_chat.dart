import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/client_activities/chat_message_list.dart';
import 'package:dayflow/features/client_activities/chat_messages.dart';
import 'package:dayflow/features/client_activities/message_composer.dart';
import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/services/chat_service.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The live chat of a project between the freelancer and the client.
class ActivityChat extends StatefulWidget {
  const ActivityChat({
    super.key,
    required this.side,
    required this.projectId,
    required this.canEdit,
  });

  final AppPortal side;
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
        if (message.projectId == widget.projectId) _messages.show(message);
      },
      onDeleted: _messages.hide,
    );
  }

  @override
  void dispose() {
    _closeConnection();
    _messages.dispose();
    super.dispose();
  }

  Future<bool> _send(String text) async {
    final editing = _editing;
    final sent = await saveWithToast(context, () async {
      final saved = editing == null
          ? await createMessage(widget.side, widget.projectId, text)
          : await updateMessage(editing.id, text);
      _messages.show(saved);
    });
    if (sent && mounted) setState(() => _editing = null);
    return sent;
  }

  Future<void> _react(ActivityMessage message, String emoji) =>
      saveWithToast(context, () async {
        final next = message.myReaction(widget.side) == emoji ? null : emoji;
        final saved = await reactToMessage(widget.side, message.id, next);
        _messages.show(saved);
      });

  Future<void> _delete(ActivityMessage message) async {
    // The message fades until it is gone, which says enough
    final deleted = await saveWithToast(
      context,
      () => deleteMessage(message.id),
      savingRowId: message.id,
    );
    if (!deleted || !mounted) return;
    _messages.hide(message.id);
    if (_editing?.id == message.id) setState(() => _editing = null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LoadView(
          queries: [_messages],
          builder: (context) => ChatMessageList(
            side: widget.side,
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
