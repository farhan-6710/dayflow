import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/app_row_menu.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// The three dots of a chat message: react, copy, and change or delete an
/// own one.
class ChatMessageMenu extends StatelessWidget {
  const ChatMessageMenu({
    super.key,
    required this.message,
    required this.onReact,
    required this.onEdit,
    required this.onDelete,
  });

  final ActivityMessage message;
  final ValueChanged<String> onReact;
  final VoidCallback onEdit;

  /// Runs once the user has confirmed.
  final VoidCallback onDelete;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: message.body));
    if (context.mounted) showAppToast(context, 'Message copied');
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete this message?',
      message: "It disappears for both of you. This can't be undone.",
      confirmLabel: 'Delete',
    );
    if (confirmed) onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Message actions',
      icon: Icon(Icons.more_vert_rounded, color: palette.mutedForeground),
      color: palette.card,
      // Wide enough for every reaction side by side.
      constraints: BoxConstraints.tightFor(
        width: AppSizes.tapTarget * ActivityMessage.reactionChoices.length,
      ),
      onSelected: (action) => action(),
      itemBuilder: (menuContext) => [
        PopupMenuItem(
          enabled: false, // Each emoji takes its own tap.
          padding: EdgeInsets.zero,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final emoji in ActivityMessage.reactionChoices)
                IconButton(
                  tooltip: emoji == message.myReaction
                      ? 'Remove $emoji'
                      : 'React $emoji',
                  style: IconButton.styleFrom(
                    backgroundColor: emoji == message.myReaction
                        ? palette.accent
                        : null,
                  ),
                  onPressed: () =>
                      Navigator.of(menuContext)
                          .pop<VoidCallback>(() => onReact(emoji)),
                  icon: Text(emoji, style: const TextStyle(fontSize: 20)),
                ),
            ],
          ),
        ),
        menuRow('Copy', Icons.copy_rounded, () => _copy(context)),
        if (message.isMine) ...[
          menuRow('Edit', Icons.edit_outlined, onEdit),
          menuRow(
            'Delete',
            Icons.delete_outline_rounded,
            () => _confirmDelete(context),
          ),
        ],
      ],
    );
  }
}
