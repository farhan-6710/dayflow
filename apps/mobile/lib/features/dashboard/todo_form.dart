import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/models/todo.dart';
import 'package:dayflow/services/todo_service.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:material_ui/material_ui.dart';

/// Adds a todo, or edits [todo].
class TodoForm extends StatefulWidget {
  const TodoForm({super.key, this.todo});

  final Todo? todo;

  @override
  State<TodoForm> createState() => _TodoFormState();
}

class _TodoFormState extends State<TodoForm> {
  late final _title = TextEditingController(text: widget.todo?.title);
  late final _details = TextEditingController(text: widget.todo?.details);

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<String> _save() async {
    final todos = AppDataScope.of(context).todos;
    final isNew = widget.todo == null;
    final todo = Todo(
      id: widget.todo?.id ?? '',
      title: _title.text.trim(),
      details: _details.text.trim(),
    );
    if (isNew) {
      await createTodo(todo);
    } else {
      await updateTodo(todo);
    }
    await todos.load();
    return isNew ? 'Todo added' : 'Todo updated';
  }

  @override
  Widget build(BuildContext context) {
    return SheetForm(
      itemName: 'todo',
      isNew: widget.todo == null,
      onSave: _save,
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
