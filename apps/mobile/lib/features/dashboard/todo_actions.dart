import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/todo_form.dart';
import 'package:dayflow/models/todo.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// Add, edit, tick, reorder and delete for todos. Each saves to Supabase.
abstract final class TodoActions {
  static const _failed = 'Could not save the todo';

  static Future<void> add(BuildContext context) async {
    final todos = AppDataScope.of(context).todos;
    final todo = await showFormSheet<Todo>(
      context,
      title: 'New todo',
      form: const TodoForm(),
    );
    if (todo == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => todos.add(todo),
      done: 'Todo added',
      failed: _failed,
    );
  }

  static Future<void> edit(BuildContext context, Todo todo) async {
    final todos = AppDataScope.of(context).todos;
    final edited = await showFormSheet<Todo>(
      context,
      title: 'Edit todo',
      form: TodoForm(initial: todo),
    );
    if (edited == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => todos.update(edited),
      done: 'Todo updated',
      failed: _failed,
    );
  }

  static Future<void> toggle(BuildContext context, Todo todo) => saveWithToast(
    context,
    () =>
        AppDataScope.of(context).todos.update(todo.copyWith(done: !todo.done)),
    done: todo.done ? 'Marked as not done' : 'Marked as done',
    failed: _failed,
  );

  static Future<void> move(BuildContext context, int from, int to) =>
      saveWithToast(
        context,
        () => AppDataScope.of(context).todos.move(from, to),
        done: 'Order saved',
        failed: 'Could not save the order',
      );

  /// [AppRowMenu] has already confirmed it.
  static Future<void> delete(BuildContext context, Todo todo) => saveWithToast(
    context,
    () => AppDataScope.of(context).todos.remove(todo.id),
    done: 'Todo deleted',
    failed: 'Could not delete the todo',
  );
}
