import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// The three dots of a chat message: react, copy, and change or delete an
/// own one.
class ChatMessageMenu extends StatelessWidget {
  const ChatMessageMenu({
    super.key,
    required this.message,
    required this.isMine,
    required this.reaction,
    required this.onReact,
    required this.onEdit,
    required this.onDelete,
  });

  final ActivityMessage message;
  final bool isMine;

  /// The user's own reaction, or null.
  final String? reaction;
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
                  tooltip: emoji == reaction ? 'Remove $emoji' : 'React $emoji',
                  style: IconButton.styleFrom(
                    backgroundColor: emoji == reaction ? palette.accent : null,
                  ),
                  onPressed: () =>
                      Navigator.of(menuContext)
                          .pop<VoidCallback>(() => onReact(emoji)),
                  icon: Text(emoji, style: const TextStyle(fontSize: 20)),
                ),
            ],
          ),
        ),
        _item('Copy', Icons.copy_rounded, () => _copy(context)),
        if (isMine) ...[
          _item('Edit', Icons.edit_outlined, onEdit),
          _item(
            'Delete',
            Icons.delete_outline_rounded,
            () => _confirmDelete(context),
          ),
        ],
      ],
    );
  }

  static PopupMenuItem<VoidCallback> _item(
    String label,
    IconData icon,
    VoidCallback action,
  ) => PopupMenuItem(
    value: action,
    child: ListTile(
      leading: Icon(icon),
      title: Text(label),
      contentPadding: EdgeInsets.zero,
    ),
  );
}
