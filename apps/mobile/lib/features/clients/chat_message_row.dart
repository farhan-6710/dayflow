import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/models/chat_message.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/app_row_menu.dart';

/// One message bubble: text, when it was sent and whether it was edited.
class ChatMessageRow extends StatelessWidget {
  const ChatMessageRow({
    super.key,
    required this.message,
    required this.onEdit,
    required this.onDelete,
  });

  final ChatMessage message;
  final VoidCallback onEdit;

  /// Runs once the user has confirmed.
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sent = message.sentAt;
    final when =
        '${DateFormatters.weekdayMonthDay(sent)}, '
        '${TimeText.format(TimeOfDay.fromDateTime(sent))}'
        '${message.edited ? ' · edited' : ''}';
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.md,
        AppSpace.sm,
        0,
        AppSpace.sm,
      ),
      decoration: BoxDecoration(
        color: palette.secondary,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.xs,
              children: [
                Text(
                  message.body,
                  style: AppTextStyles.body.copyWith(color: palette.foreground),
                ),
                Text(
                  when,
                  style: AppTextStyles.caption.copyWith(
                    color: palette.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          AppRowMenu(
            itemName: 'this message',
            deleteMessage: "It will be removed from the conversation. This can't be undone.",
            onEdit: onEdit,
            onDelete: onDelete,
          ),
        ],
      ),
    );
  }
}
