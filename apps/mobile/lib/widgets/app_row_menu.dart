import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';

/// One more row-menu entry, between Edit and Delete.
typedef MenuAction = ({String label, IconData icon, VoidCallback onSelected});

/// The three dots on a row or card: Edit, an [extra] action, and Delete after
/// a confirmation.
class AppRowMenu extends StatelessWidget {
  const AppRowMenu({
    super.key,
    required this.itemName,
    required this.onEdit,
    required this.onDelete,
    this.extra,
    this.deleteMessage = "This can't be undone.",
  });

  final String itemName;
  final VoidCallback onEdit;
  final MenuAction? extra;

  /// What the confirmation says goes with the item.
  final String deleteMessage;

  /// Runs only once the user has confirmed.
  final VoidCallback onDelete;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete "$itemName"?',
      message: deleteMessage,
      confirmLabel: 'Delete',
    );
    if (confirmed) onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final extra = this.extra;
    return PopupMenuButton<VoidCallback>(
      tooltip: 'Actions for $itemName',
      icon: Icon(Icons.more_vert_rounded, size: 22, color: palette.foreground),
      color: palette.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      constraints: const BoxConstraints(minWidth: 140),
      padding: EdgeInsets.zero,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        menuRow('Edit', Icons.edit_outlined, onEdit),
        if (extra != null) menuRow(extra.label, extra.icon, extra.onSelected),
        menuRow(
          'Delete',
          Icons.delete_outline_rounded,
          () => _confirmDelete(context),
        ),
      ],
    );
  }
}

/// One row of a popup menu: an icon and a label. Choosing it runs [action].
PopupMenuItem<VoidCallback> menuRow(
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
