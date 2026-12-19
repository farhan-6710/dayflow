import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/note.dart';
import 'package:dayflow/services/note_service.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/app_row_menu.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// The three dots on a note's page: Duplicate, and Delete after a
/// confirmation. Both act on the saved note.
class NoteMenu extends StatelessWidget {
  const NoteMenu({super.key, required this.note, required this.onChanged});

  final Note note;

  /// Loads the project's notes again.
  final Future<void> Function() onChanged;

  Future<void> _duplicate(BuildContext context) =>
      saveWithToast(context, () async {
        await createNote(note.copyWith(title: '${note.displayTitle} (copy)'));
        await onChanged();
      }, done: 'Note duplicated');

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete "${note.displayTitle}"?',
      message: "This can't be undone.",
      confirmLabel: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    final deleted = await saveWithToast(
      context,
      () => deleteNote(note.id),
      done: 'Note deleted',
    );
    if (!deleted) return;
    onChanged();
    // Skips the unsaved-changes check: the note is gone either way
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<VoidCallback>(
      tooltip: 'More note actions',
      icon: Icon(Icons.more_vert_rounded, color: context.palette.foreground),
      color: context.palette.card,
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        menuRow('Duplicate', Icons.copy_rounded, () => _duplicate(context)),
        menuRow('Delete', Icons.delete_outline_rounded, () => _delete(context)),
      ],
    );
  }
}
