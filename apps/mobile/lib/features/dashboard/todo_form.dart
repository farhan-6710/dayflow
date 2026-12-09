import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/todo.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// New or edit todo: title and details. Saves a [Todo].
class TodoForm extends StatefulWidget {
  const TodoForm({super.key, this.initial});

  /// The todo being edited, or null for a new one.
  final Todo? initial;

  @override
  State<TodoForm> createState() => _TodoFormState();
}

class _TodoFormState extends State<TodoForm> {
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _details = TextEditingController(text: widget.initial?.details);

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  Todo _build() {
    final initial = widget.initial;
    final title = _title.text.trim();
    final details = _details.text.trim();
    if (initial != null) {
      return initial.copyWith(title: title, details: details);
    }
    return Todo(id: ListStore.newId(), title: title, details: details);
  }

  @override
  Widget build(BuildContext context) {
    return SheetForm<Todo>(
      onSave: _build,
      fields: [
        AppTextField(
          label: 'Title',
          controller: _title,
          validator: requiredField('Title'),
        ),
        AppTextField(label: 'Details (optional)', controller: _details),
      ],
    );
  }
}
