import 'package:dayflow/models/note.dart';
import 'package:dayflow/services/note_service.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/menus/app_menu_button.dart';
import 'package:dayflow/widgets/menus/dropdown_row.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The three dots on a note's page: Duplicate, and Delete after a
/// confirmation. Both act on the saved note.
class NoteMenu extends StatelessWidget {
  const NoteMenu({super.key, required this.note, required this.onChanged});

  final Note note;

  /// Loads the project's notes again.
  final Future<void> Function() onChanged;

  Future<void> _duplicate(BuildContext context) => saveWithToast(
    context,
    () async {
      await createNote(note.copyWith(title: '${note.displayTitle} (copy)'));
      await onChanged();
    },
    done: 'Note duplicated',
    savingText: 'Duplicating note',
    item: note.displayTitle,
  );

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
      savingText: 'Deleting note',
      item: note.displayTitle,
    );
    if (!deleted) return;
    onChanged();
    // Skips the unsaved-changes check: the note is gone either way
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AppMenuButton(
      label: 'More note actions',
      rows: [
        DropdownRow(
          label: 'Duplicate',
          icon: Icons.copy_rounded,
          value: () => _duplicate(context),
        ),
        DropdownRow(
          label: 'Delete',
          icon: Icons.delete_outline_rounded,
          value: () => _delete(context),
          isDanger: true,
        ),
      ],
    );
  }
}
