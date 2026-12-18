import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_routes.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/models/note.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// One note: drag handle, title and category; tap opens it, the bin deletes it.
class NoteRow extends StatelessWidget {
  const NoteRow({super.key, required this.note, required this.index});

  final Note note;

  /// Its place in the list, which the drag handle reports.
  final int index;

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
      () => AppDataScope.of(context).notes.delete(note),
      done: 'Note deleted',
      failed: 'Could not delete the note',
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.note,
        arguments: (projectId: note.projectId, noteId: note.id),
      ),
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
                  style: AppTextStyles.body.copyWith(color: palette.foreground),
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
          IconButton(
            tooltip: 'Delete ${note.displayTitle}',
            onPressed: () => _delete(context),
            icon: Icon(Icons.delete_outline_rounded, color: palette.foreground),
          ),
        ],
      ),
    );
  }
}
