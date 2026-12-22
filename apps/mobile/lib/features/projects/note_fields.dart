import 'package:dayflow/features/projects/note_body_editor.dart';
import 'package:dayflow/models/note.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/forms/app_dropdown_field.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:material_ui/material_ui.dart';

/// What a note holds: its title, category and Markdown text.
class NoteFields extends StatelessWidget {
  const NoteFields({
    super.key,
    required this.title,
    required this.body,
    required this.category,
    required this.onCategory,
    required this.startInPreview,
  });

  final TextEditingController title;
  final TextEditingController body;
  final NoteCategory category;
  final ValueChanged<NoteCategory> onCategory;

  /// A saved note opens to be read, a new one to be written.
  final bool startInPreview;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.lg,
    children: [
      AppTextField(label: 'Title', hint: 'Untitled note', controller: title),
      AppDropdownField<NoteCategory>(
        label: 'Category',
        value: category,
        options: [for (final c in NoteCategory.values) (c, c.label)],
        onChanged: onCategory,
      ),
      NoteBodyEditor(controller: body, startInPreview: startInPreview),
    ],
  );
}
