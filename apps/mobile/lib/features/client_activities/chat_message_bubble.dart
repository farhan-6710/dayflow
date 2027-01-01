import 'package:dayflow/features/client_activities/chat_message_menu.dart';
import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/saving_row.dart';
import 'package:material_ui/material_ui.dart';

/// One chat message: own ones on the right, the other person's on the left,
/// with its reactions underneath and the three dots beside it.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.side,
    required this.message,
    required this.canEdit,
    required this.onReact,
    required this.onEdit,
    required this.onDelete,
  });

  final AppPortal side;
  final ActivityMessage message;
  final bool canEdit;
  final ValueChanged<String> onReact;
  final VoidCallback onEdit;

  /// Runs once the user has confirmed.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine(side);
    final reactions = message.reactions.join(' ');
    return SavingRow(
      id: message.id,
      child: Padding(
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
                  _Words(side: side, message: message),
                  if (reactions.isNotEmpty)
                    Text(reactions, semanticsLabel: 'Reactions: $reactions'),
                ],
              ),
            ),
            if (canEdit)
              ChatMessageMenu(
                side: side,
                message: message,
                onReact: onReact,
                onEdit: onEdit,
                onDelete: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}

/// The text on its coloured background, and when it was sent.
class _Words extends StatelessWidget {
  const _Words({required this.side, required this.message});

  final AppPortal side;
  final ActivityMessage message;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isMine = message.isMine(side);
    final ink = isMine ? palette.onBrand : palette.foreground;
    final writer = isMine ? 'You' : 'The ${side.otherPerson}';
    final day = DateFormatters.monthDay(message.sentAt);
    final time = TimeText.format(TimeOfDay.fromDateTime(message.sentAt));
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.sm,
      ),
      decoration: BoxDecoration(
        color: isMine ? palette.brand : palette.muted,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(
            message.body,
            semanticsLabel: '$writer: ${message.body}',
            style: AppTextStyles.body.copyWith(color: ink),
          ),
          Text(
            message.isEdited ? 'Edited · $day, $time' : '$day, $time',
            style: AppTextStyles.caption.copyWith(color: ink),
          ),
        ],
      ),
    );
  }
}
