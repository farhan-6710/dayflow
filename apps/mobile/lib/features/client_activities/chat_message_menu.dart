import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/menus/app_menu_button.dart';
import 'package:dayflow/widgets/menus/dropdown_row.dart';
import 'package:dayflow/widgets/saving_row.dart';
import 'package:dayflow/widgets/toast/app_toast.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The three dots of a chat message: react, copy, and change or delete an
/// own one.
class ChatMessageMenu extends StatelessWidget {
  const ChatMessageMenu({
    super.key,
    required this.side,
    required this.message,
    required this.onReact,
    required this.onEdit,
    required this.onDelete,
  });

  final AppPortal side;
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
    if (SavingRow.isSavingIn(context)) return const RowSpinner();
    return AppMenuButton(
      label: 'Message actions',
      color: context.palette.mutedForeground,
      rows: [
        _Reactions(mine: message.myReaction(side), onReact: onReact),
        DropdownRow(
          label: 'Copy',
          icon: Icons.copy_rounded,
          value: () => _copy(context),
        ),
        if (message.isMine(side)) ...[
          DropdownRow(label: 'Edit', icon: Icons.edit_outlined, value: onEdit),
          DropdownRow(
            label: 'Delete',
            icon: Icons.delete_outline_rounded,
            value: () => _confirmDelete(context),
            isDanger: true,
          ),
        ],
      ],
    );
  }
}

/// The emojis on top of the menu, side by side. The own one is marked.
class _Reactions extends StatelessWidget {
  const _Reactions({required this.mine, required this.onReact});

  final String? mine;
  final ValueChanged<String> onReact;

  @override
  Widget build(BuildContext context) => Wrap(
    children: [
      for (final emoji in ActivityMessage.reactionChoices)
        IconButton(
          tooltip: emoji == mine ? 'Remove $emoji' : 'React $emoji',
          style: IconButton.styleFrom(
            backgroundColor: emoji == mine ? context.palette.muted : null,
          ),
          onPressed: () =>
              Navigator.of(context).pop<VoidCallback>(() => onReact(emoji)),
          icon: Text(emoji, style: const TextStyle(fontSize: 20)),
        ),
    ],
  );
}
