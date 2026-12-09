import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';

/// One extra row-menu entry, shown between Edit and Delete.
typedef MenuAction = ({String label, IconData icon, VoidCallback onSelected});

/// The three dots on a row or card: Edit, any [extra] actions, and Delete
/// after a confirmation.
class AppRowMenu extends StatelessWidget {
  const AppRowMenu({
    super.key,
    required this.itemName,
    required this.onEdit,
    required this.onDelete,
    this.extra = const [],
    this.deleteMessage = "This can't be undone.",
  });

  final String itemName;
  final VoidCallback onEdit;
  final List<MenuAction> extra;

  /// What the delete confirmation says goes with the item.
  final String deleteMessage;

  /// Runs only once the user has confirmed the delete.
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
    return PopupMenuButton<String>(
      tooltip: 'Actions for $itemName',
      icon: Icon(Icons.more_vert_rounded, size: 22, color: palette.foreground),
      color: palette.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      constraints: const BoxConstraints(minWidth: 140),
      padding: EdgeInsets.zero,
      onSelected: (action) => switch (action) {
        'Edit' => onEdit(),
        'Delete' => _confirmDelete(context),
        _ => extra.firstWhere((item) => item.label == action).onSelected(),
      },
      itemBuilder: (_) => [
        const PopupMenuItem(
          value: 'Edit',
          child: ListTile(
            leading: Icon(Icons.edit_outlined),
            title: Text('Edit'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        for (final item in extra)
          PopupMenuItem(
            value: item.label,
            child: ListTile(
              leading: Icon(item.icon),
              title: Text(item.label),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        const PopupMenuItem(
          value: 'Delete',
          child: ListTile(
            leading: Icon(Icons.delete_outline_rounded),
            title: Text('Delete'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}
