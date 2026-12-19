import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/projects/note_body_editor.dart';
import 'package:dayflow/features/projects/note_menu.dart';
import 'package:dayflow/features/projects/unsaved_changes_guard.dart';
import 'package:dayflow/models/note.dart';
import 'package:dayflow/services/note_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/busy_label.dart';
import 'package:dayflow/widgets/page_scaffold.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// One note: title, category and the Markdown text, with Save. Leaving with
/// unsaved changes asks first.
class NoteScreen extends StatefulWidget {
  const NoteScreen({
    super.key,
    required this.projectId,
    required this.note,
    required this.onChanged,
  });

  final String projectId;

  /// Null for a new note, which is stored on its first Save.
  final Note? note;

  /// Loads the project's notes again.
  final Future<void> Function() onChanged;

  @override
  State<NoteScreen> createState() => _NoteScreenState();
}

class _NoteScreenState extends State<NoteScreen> {
  late Note _saved =
      widget.note ??
      Note(id: '', projectId: widget.projectId, title: '', body: '');
  late final _title = TextEditingController(text: _saved.title);
  late final _body = TextEditingController(text: _saved.body);
  late NoteCategory _category = _saved.category;
  bool _isSaving = false;

  bool get _isNew => _saved.id.isEmpty;

  bool get _isDirty =>
      _title.text != _saved.title ||
      _body.text != _saved.body ||
      _category != _saved.category;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  /// What is typed stays on the screen if it can't be saved.
  Future<void> _save() async {
    final note = _saved.copyWith(
      title: _title.text.trim(),
      body: _body.text,
      category: _category,
    );
    setState(() => _isSaving = true);
    final saved = await saveWithToast(context, () async {
      _saved = await (_isNew ? createNote(note) : updateNote(note));
      await widget.onChanged();
    }, done: 'Note saved');
    if (!mounted) return;
    // The server gives an empty title a name. Typing that went on stays
    if (saved && _title.text.trim() == note.title) {
      _title.text = _saved.title;
    }
    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds on typing, so leaving knows about the latest text
    return ListenableBuilder(
      listenable: Listenable.merge([_title, _body]),
      builder: (context, _) => UnsavedChangesGuard(
        isDirty: _isDirty,
        child: PageScaffold(
          title: _isNew ? 'New note' : 'Note',
          actions: [
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: BusyLabel('Save', isBusy: _isSaving),
            ),
            if (!_isNew) NoteMenu(note: _saved, onChanged: widget.onChanged),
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
            NoteBodyEditor(
              controller: _body,
              startInPreview: widget.note != null,
            ),
          ],
        ),
      ),
    );
  }
}
