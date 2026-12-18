import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/chat_data.dart';
import 'package:dayflow/features/client_activities/chat_message_bubble.dart';
import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/widgets/app_empty_state.dart';

/// The messages of a chat, starting at the newest, or why there are none.
class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    required this.chat,
    required this.canEdit,
    required this.onReact,
    required this.onEdit,
    required this.onDelete,
  });

  static const double _height = 380;

  final ChatData chat;
  final bool canEdit;
  final void Function(ActivityMessage message, String emoji) onReact;
  final ValueChanged<ActivityMessage> onEdit;
  final ValueChanged<ActivityMessage> onDelete;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: ListenableBuilder(
        listenable: Listenable.merge([chat, chat.failed]),
        builder: (context, _) => switch (chat.value) {
          null when chat.failed.value => const AppEmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'The chat did not load',
            message: 'It opens by itself once the connection is back.',
          ),
          null => const Center(child: CircularProgressIndicator()),
          [] => const AppEmptyState(
            icon: Icons.forum_outlined,
            title: 'No messages yet',
            message: 'What you write here goes straight to the other side.',
          ),
          // Reversed, so it starts at the newest message and stays there.
          final messages => ListView.builder(
            reverse: true,
            itemCount: messages.length,
            itemBuilder: (_, index) {
              final message = messages[messages.length - 1 - index];
              return ChatMessageBubble(
                key: ValueKey(message.id),
                message: message,
                side: chat.side,
                canEdit: canEdit,
                onReact: (emoji) => onReact(message, emoji),
                onEdit: () => onEdit(message),
                onDelete: () => onDelete(message),
              );
            },
          ),
        },
      ),
    );
  }
}
