import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/features/projects/note_body_editor.dart';
import 'package:dayflow/features/projects/note_menu.dart';
import 'package:dayflow/models/note.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';
import 'package:dayflow/widgets/unsaved_changes_guard.dart';

/// One note: title, category and the Markdown body, with Save as the one
/// primary action. Leaving with unsaved changes asks first.
class NoteScreen extends StatefulWidget {
  const NoteScreen({super.key, required this.projectId, this.noteId});

  final String projectId;

  /// Null for a new note, which is only stored on its first Save.
  final String? noteId;

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  late Note _saved = _load();
  late final _title = TextEditingController(text: _saved.title);
  late final _body = TextEditingController(text: _saved.body);
  late NoteCategory _category = _saved.category;
  late bool _isNew = widget.noteId == null;

  Note _load() {
    final existing = widget.noteId == null
        ? null
        : AppDataScope.of(context).notes.byId(widget.noteId!);
    return existing ??
        Note(
          id: ListStore.newId(),
          projectId: widget.projectId,
          title: '',
          body: '',
          updatedAt: DateTime.now(),
        );
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  bool get _isDirty =>
      _title.text != _saved.title ||
      _body.text != _saved.body ||
      _category != _saved.category;

  void _save() {
    final store = AppDataScope.of(context).notes;
    final note = _saved.copyWith(
      title: _title.text.trim(),
      body: _body.text,
      category: _category,
    );
    _isNew ? store.add(note) : store.update(note);
    setState(() {
      _saved = note;
      _title.text = note.title;
      _isNew = false;
    });
    showAppToast(context, 'Note saved');
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds on typing so Save and the leave check see the latest text.
    return ListenableBuilder(
      listenable: Listenable.merge([_title, _body]),
      builder: (context, _) => UnsavedChangesGuard(
        isDirty: _isDirty,
        child: DetailScaffold(
          title: _isNew ? 'New note' : 'Note',
          actions: [
            FilledButton(onPressed: _save, child: const Text('Save')),
            if (!_isNew) NoteMenu(note: _saved),
          ],
          children: [
            AppTextField(
              label: 'Title',
              hint: 'Untitled note',
              controller: _title,
            ),
            const SizedBox(height: AppSpace.lg),
            AppDropdownField<NoteCategory>(
              label: 'Category',
              value: _category,
              options: [for (final c in NoteCategory.values) (c, c.label)],
              onChanged: (category) => setState(() => _category = category),
            ),
            const SizedBox(height: AppSpace.lg),
            NoteBodyEditor(controller: _body, startInPreview: !_isNew),
          ],
        ),
      ),
    );
  }
}
