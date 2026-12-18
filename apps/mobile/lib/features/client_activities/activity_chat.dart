import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/chat_data.dart';
import 'package:dayflow/features/client_activities/chat_message_list.dart';
import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/widgets/message_composer.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// The chat of one project between the freelancer and the client. Messages
/// show the moment they are saved, on both sides.
class ActivityChat extends StatefulWidget {
  const ActivityChat({
    super.key,
    required this.projectId,
    required this.side,
    required this.canEdit,
  });

  final String projectId;

  /// Who is writing here.
  final RaisedBy side;
  final bool canEdit;

  @override
  State<ActivityChat> createState() => _ActivityChatState();
}

class _ActivityChatState extends State<ActivityChat> {
  late final ChatData _chat;

  /// The message being edited, or null when writing a new one.
  ActivityMessage? _editing;

  @override
  void initState() {
    super.initState();
    _chat = ChatData(
      AppDataScope.of(context).services.chat,
      projectId: widget.projectId,
      side: widget.side,
    );
  }

  @override
  void dispose() {
    _chat.dispose();
    super.dispose();
  }

  Future<bool> _send(String text) async {
    final editing = _editing;
    final sent = await saveQuietly(
      context,
      () => editing == null ? _chat.send(text) : _chat.edit(editing, text),
    );
    if (sent && mounted) setState(() => _editing = null);
    return sent;
  }

  Future<void> _delete(ActivityMessage message) async {
    final deleted = await saveQuietly(context, () => _chat.delete(message));
    final wasEdited = _editing?.id == message.id;
    if (deleted && wasEdited && mounted) setState(() => _editing = null);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ChatMessageList(
          chat: _chat,
          canEdit: widget.canEdit,
          onReact: (message, emoji) =>
              saveQuietly(context, () => _chat.react(message, emoji)),
          onEdit: (message) => setState(() => _editing = message),
          onDelete: _delete,
        ),
        if (widget.canEdit)
          MessageComposer(
            // A new key refills the field when editing starts or ends.
            key: ValueKey(_editing?.id),
            initialText: _editing?.body ?? '',
            isEditing: _editing != null,
            hint: 'Write a message',
            onSend: _send,
            onCancel: () => setState(() => _editing = null),
          ),
      ],
    );
  }
}
