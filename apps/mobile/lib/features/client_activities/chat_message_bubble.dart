import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_activities/chat_message_menu.dart';
import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

/// One chat message: own ones on the right, the other side's on the left,
/// with its reactions underneath and the three dots beside it.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.side,
    required this.canEdit,
    required this.onReact,
    required this.onEdit,
    required this.onDelete,
  });

  final ActivityMessage message;

  /// Who is looking at it.
  final RaisedBy side;
  final bool canEdit;
  final ValueChanged<String> onReact;
  final VoidCallback onEdit;

  /// Runs once the user has confirmed.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isMine = message.raisedBy == side;
    final ink = isMine ? palette.primaryForeground : palette.foreground;
    final sent = message.sentAt;
    final when =
        '${message.isEdited ? 'Edited · ' : ''}'
        '${DateFormatters.monthDay(sent)}, '
        '${TimeText.format(TimeOfDay.fromDateTime(sent))}';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Row(
        textDirection: isMine ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: isMine
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.sm,
                  ),
                  decoration: BoxDecoration(
                    color: isMine ? palette.primary : palette.secondary,
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        message.body,
                        semanticsLabel:
                            '${isMine ? 'You' : 'Them'}: ${message.body}',
                        style: AppTextStyles.body.copyWith(color: ink),
                      ),
                      Text(
                        when,
                        style: AppTextStyles.caption.copyWith(color: ink),
                      ),
                    ],
                  ),
                ),
                if (message.reactions.isNotEmpty)
                  Text(
                    message.reactions.join(' '),
                    semanticsLabel: 'Reactions: ${message.reactions.join(' ')}',
                  ),
              ],
            ),
          ),
          if (canEdit)
            ChatMessageMenu(
              message: message,
              isMine: isMine,
              reaction: message.reactionOf(side),
              onReact: onReact,
              onEdit: onEdit,
              onDelete: onDelete,
            ),
        ],
      ),
    );
  }
}
