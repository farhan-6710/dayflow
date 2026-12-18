import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_routes.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/projects/note_row.dart';
import 'package:dayflow/models/note.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// A project's notes: open, add, delete, and drag to reorder.
class NotesSection extends StatelessWidget {
  const NotesSection({super.key, required this.projectId, required this.notes});

  final String projectId;

  /// This project's notes, in their saved order.
  final List<Note> notes;

  /// Reorders within the project by moving the note in the whole notes list.
  Future<bool> _reorder(BuildContext context, int oldIndex, int newIndex) {
    final store = AppDataScope.of(context).notes;
    final all = store.value;
    return saveWithToast(
      context,
      () => store.moveAndSave(
        all.indexOf(notes[oldIndex]),
        all.indexOf(notes[newIndex]),
        belongs: (note) => note.projectId == projectId,
      ),
      done: 'Order saved',
      failed: 'Could not save the order',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        children: [
          AppSectionHeader(
            title: 'Notes',
            trailing: AppIconButton(
              icon: Icons.add_rounded,
              label: 'New note',
              onPressed: () => Navigator.of(context).pushNamed(
                AppRoutes.note,
                arguments: (projectId: projectId, noteId: null),
              ),
            ),
          ),
          if (notes.isEmpty)
            const AppEmptyState(
              icon: Icons.note_alt_outlined,
              title: 'No notes yet',
              message: 'Add meeting notes, research and decisions here.',
            )
          else
            // The page scrolls, so the list sizes to its rows.
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorderItem: (from, to) => _reorder(context, from, to),
              children: [
                for (final (index, note) in notes.indexed)
                  NoteRow(key: ValueKey(note.id), note: note, index: index),
              ],
            ),
        ],
      ),
    );
  }
}
