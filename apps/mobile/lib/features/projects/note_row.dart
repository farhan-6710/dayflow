import 'package:dayflow/models/note.dart';
import 'package:dayflow/services/note_service.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/saving_row.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// One note: drag handle, title and category; tap opens it, the bin deletes it.
class NoteRow extends StatelessWidget {
  const NoteRow({
    super.key,
    required this.note,
    required this.index,
    required this.onOpen,
    required this.onDeleted,
  });

  final Note note;

  /// Its place in the list, which the drag handle reports.
  final int index;
  final VoidCallback onOpen;
  final Future<void> Function() onDeleted;

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Delete "${note.displayTitle}"?',
      message: "This can't be undone.",
      confirmLabel: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    await saveWithToast(
      context,
      () async {
        await deleteNote(note.id);
        await onDeleted();
      },
      done: 'Note deleted',
      savingText: 'Deleting note',
      item: note.displayTitle,
      savingRowId: note.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SavingRow(
      id: note.id,
      child: InkWell(
        onTap: onOpen,
        child: Row(
          children: [
            ReorderableDragStartListener(
              index: index,
              child: Semantics(
                label: 'Reorder ${note.displayTitle}',
                child: SizedBox.square(
                  dimension: 48,
                  child: Icon(
                    Icons.drag_indicator_rounded,
                    color: palette.mutedForeground,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    note.displayTitle,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      color: palette.foreground,
                    ),
                  ),
                  Text(
                    note.category.label,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            // Its own context, inside the SavingRow, so it knows when it is saving
            Builder(
              builder: (inRow) => SavingRow.isSavingIn(inRow)
                  ? const RowSpinner()
                  : IconButton(
                      tooltip: 'Delete ${note.displayTitle}',
                      onPressed: () => _delete(context),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: palette.foreground,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
