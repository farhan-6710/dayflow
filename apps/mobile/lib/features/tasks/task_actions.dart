import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// Add, edit and delete for calendar tasks. Each saves to Supabase, then toasts.
abstract final class TaskActions {
  static const _failed = 'Could not save the task';

  /// [day] is the calendar's selected day, where the new task starts.
  static Future<void> add(BuildContext context, DateTime day) async {
    final tasks = AppDataScope.of(context).tasks;
    final task = await showFormSheet<Task>(
      context,
      title: 'New task',
      form: TaskForm(day: day),
    );
    if (task == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => tasks.add(task),
      done: 'Task added',
      failed: _failed,
    );
  }

  static Future<void> edit(BuildContext context, Task task) async {
    final tasks = AppDataScope.of(context).tasks;
    final edited = await showFormSheet<Task>(
      context,
      title: 'Edit task',
      form: TaskForm(initial: task, day: task.date ?? DateTime.now()),
    );
    if (edited == null || !context.mounted) return;
    await saveWithToast(
      context,
      () => tasks.update(edited),
      done: 'Task updated',
      failed: _failed,
    );
  }

  /// [AppRowMenu] has already confirmed it.
  static Future<void> delete(BuildContext context, Task task) => saveWithToast(
    context,
    () => AppDataScope.of(context).tasks.remove(task.id),
    done: 'Task deleted',
    failed: 'Could not delete the task',
  );
}
