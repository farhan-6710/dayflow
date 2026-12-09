import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/note.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// The note's more menu: Duplicate, and Delete after a confirmation.
/// Both act on the saved note.
class NoteMenu extends StatelessWidget {
  const NoteMenu({super.key, required this.note});

  final Note note;

  void _duplicate(BuildContext context) {
    AppDataScope.of(context).notes.add(
      note.copyWith(
        id: ListStore.newId(),
        title: '${note.displayTitle} (copy)',
      ),
    );
    showAppToast(context, 'Note duplicated');
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete "${note.displayTitle}"?',
      message: "This can't be undone.",
      confirmLabel: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    AppDataScope.of(context).notes.remove(note.id);
    showAppToast(context, 'Note deleted');
    // Skips the unsaved-changes check: the note is gone either way.
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'More note actions',
      icon: Icon(Icons.more_vert_rounded, color: context.palette.foreground),
      color: context.palette.card,
      onSelected: (action) =>
          action == 'Duplicate' ? _duplicate(context) : _delete(context),
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'Duplicate',
          child: ListTile(
            leading: Icon(Icons.copy_rounded),
            title: Text('Duplicate'),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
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
