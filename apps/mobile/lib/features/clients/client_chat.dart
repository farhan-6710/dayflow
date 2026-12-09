import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/features/clients/chat_composer.dart';
import 'package:dayflow/features/clients/chat_message_row.dart';
import 'package:dayflow/models/chat_message.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// Notes and updates about a client, oldest first: send, edit and delete.
class ClientChat extends StatefulWidget {
  const ClientChat({
    super.key,
    required this.clientId,
    required this.clientName,
    required this.messages,
  });

  final String clientId;
  final String clientName;
  final List<ChatMessage> messages;

  @override
  State<ClientChat> createState() => _ClientChatState();
}

class _ClientChatState extends State<ClientChat> {
  /// The message being edited, or null when writing a new one.
  ChatMessage? _editing;

  void _send(String text) {
    final store = AppDataScope.of(context).messages;
    final editing = _editing;
    if (editing == null) {
      store.add(
        ChatMessage(
          id: ListStore.newId(),
          clientId: widget.clientId,
          body: text,
          sentAt: DateTime.now(),
        ),
      );
      showAppToast(context, 'Message sent');
    } else {
      store.update(
        ChatMessage(
          id: editing.id,
          clientId: editing.clientId,
          body: text,
          sentAt: editing.sentAt,
          edited: true,
        ),
      );
      showAppToast(context, 'Message updated');
    }
    setState(() => _editing = null);
  }

  void _delete(ChatMessage message) {
    AppDataScope.of(context).messages.remove(message.id);
    showAppToast(context, 'Message deleted');
  }

  @override
  Widget build(BuildContext context) {
    final messages = [...widget.messages]
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        spacing: AppSpace.sm,
        children: [
          const AppSectionHeader(title: 'Conversation'),
          if (messages.isEmpty)
            AppEmptyState(
              icon: Icons.forum_outlined,
              title: 'No messages yet',
              message:
                  'Keep notes and updates about ${widget.clientName} here.',
            ),
          for (final message in messages)
            ChatMessageRow(
              key: ValueKey(message.id),
              message: message,
              onEdit: () => setState(() => _editing = message),
              onDelete: () => _delete(message),
            ),
          ChatComposer(
            // A new key refills the field when editing starts or ends.
            key: ValueKey(_editing?.id),
            initialText: _editing?.body ?? '',
            isEditing: _editing != null,
            onSend: _send,
            onCancel: () => setState(() => _editing = null),
          ),
        ],
      ),
    );
  }
}
