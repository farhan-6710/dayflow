import 'package:dayflow/features/client_activities/chat_message_bubble.dart';
import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:material_ui/material_ui.dart';

/// The messages of a chat, starting at the newest.
class ChatMessageList extends StatelessWidget {
  const ChatMessageList({
    super.key,
    required this.side,
    required this.messages,
    required this.canEdit,
    required this.onReact,
    required this.onEdit,
    required this.onDelete,
  });

  static const double _height = 380;

  final AppPortal side;

  /// Oldest first.
  final List<ActivityMessage> messages;
  final bool canEdit;
  final void Function(ActivityMessage message, String emoji) onReact;
  final ValueChanged<ActivityMessage> onEdit;
  final ValueChanged<ActivityMessage> onDelete;

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return AppEmptyState(
        icon: Icons.forum_outlined,
        title: 'No messages yet',
        message:
            'What you write here goes straight to the ${side.otherPerson}.',
      );
    }
    return SizedBox(
      height: _height,
      // Reversed, so it starts at the newest message and stays there
      child: ListView.builder(
        reverse: true,
        itemCount: messages.length,
        itemBuilder: (_, index) {
          final message = messages[messages.length - 1 - index];
          return ChatMessageBubble(
            key: ValueKey(message.id),
            side: side,
            message: message,
            canEdit: canEdit,
            onReact: (emoji) => onReact(message, emoji),
            onEdit: () => onEdit(message),
            onDelete: () => onDelete(message),
          );
        },
      ),
    );
  }
}
