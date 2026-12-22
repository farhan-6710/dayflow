import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/projects/note_row.dart';
import 'package:dayflow/features/projects/note_screen.dart';
import 'package:dayflow/models/note.dart';
import 'package:dayflow/services/note_service.dart';
import 'package:dayflow/utils/move_item.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/cards/section_empty.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The Notes tab of a project: open, add, delete, and drag to reorder.
class NotesSection extends StatelessWidget {
  const NotesSection({super.key, required this.projectId, required this.notes});

  final String projectId;
  final Query<List<Note>> notes;

  /// Opens [note], or a new one for null.
  void _open(BuildContext context, Note? note) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          NoteScreen(projectId: projectId, note: note, onChanged: notes.load),
    ),
  );

  /// Shows the new order at once, saves it, then loads the saved one.
  Future<void> _reorder(BuildContext context, int from, int to) async {
    final moved = moveItem(notes.data!, from, to);
    notes.setData(moved);
    await saveWithToast(
      context,
      () => reorderNotes([for (final note in moved) note.id]),
      done: 'Order saved',
    );
    await notes.load();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Notes',
      summary: 'Meetings, research and decisions',
      trailing: AppAddButton(
        label: 'New note',
        onPressed: () => _open(context, null),
      ),
      children: [
        const Divider(),
        LoadView(
          queries: [notes],
          builder: (context) => notes.data!.isEmpty
              ? const SectionEmpty('No notes yet. Add one with the + button.')
              // The page scrolls, so the list sizes to its rows
              : ReorderableListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  onReorderItem: (from, to) => _reorder(context, from, to),
                  children: [
                    for (final (index, note) in notes.data!.indexed)
                      NoteRow(
                        key: ValueKey(note.id),
                        note: note,
                        index: index,
                        onOpen: () => _open(context, note),
                        onDeleted: notes.load,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
