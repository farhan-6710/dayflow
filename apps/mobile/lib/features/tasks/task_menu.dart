import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/task_service.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/menus/app_row_menu.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The three dots of a task, on Home and on its own page: Edit and Delete.
class TaskMenu extends StatelessWidget {
  const TaskMenu({super.key, required this.task});

  final Task task;

  Future<void> _delete(BuildContext context) async {
    final data = AppDataScope.of(context);
    await saveWithToast(
      context,
      () async {
        await deleteTask(task.id);
        await data.loadTasks();
      },
      done: 'Task deleted',
      savingText: 'Deleting task',
      item: task.title,
      savingRowId: task.id,
    );
  }

  @override
  Widget build(BuildContext context) => AppRowMenu(
    itemName: task.title,
    onEdit: () => showFormSheet(
      context,
      title: 'Edit task',
      form: TaskForm(task: task, day: task.date ?? DateTime.now()),
    ),
    onDelete: () => _delete(context),
  );
}
