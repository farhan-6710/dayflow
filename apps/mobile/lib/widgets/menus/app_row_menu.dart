import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/saving_row.dart';
import 'package:dayflow/widgets/menus/app_menu_button.dart';
import 'package:dayflow/widgets/menus/dropdown_row.dart';
import 'package:material_ui/material_ui.dart';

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
    if (SavingRow.isSavingIn(context)) return const RowSpinner();
    final extra = this.extra;
    return AppMenuButton(
      label: 'Actions for $itemName',
      rows: [
        DropdownRow(label: 'Edit', icon: Icons.edit_outlined, value: onEdit),
        if (extra != null)
          DropdownRow(
            label: extra.label,
            icon: extra.icon,
            value: extra.onSelected,
          ),
        DropdownRow(
          label: 'Delete',
          icon: Icons.delete_outline_rounded,
          value: () => _confirmDelete(context),
          isDanger: true,
        ),
      ],
    );
  }
}
