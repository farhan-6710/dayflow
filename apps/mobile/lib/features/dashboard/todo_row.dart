import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/todo_drag_handle.dart';
import 'package:dayflow/features/dashboard/todo_form.dart';
import 'package:dayflow/models/todo.dart';
import 'package:dayflow/services/todo_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/saving_row.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/menus/app_row_menu.dart';
import 'package:dayflow/widgets/soft_chip.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// One todo: checkbox, title and details, the row menu and the drag handle.
class TodoRow extends StatelessWidget {
  const TodoRow({super.key, required this.todo, this.dragIndex});

  final Todo todo;

  /// Its place in the list, for the drag handle. Null shows no handle.
  final int? dragIndex;

  Future<void> _tick(BuildContext context) async {
    final todos = AppDataScope.of(context).todos;
    await saveWithToast(
      context,
      () async {
        await updateTodoStatus(todo.id, isDone: !todo.isDone);
        await todos.load();
      },
      done: todo.isDone ? 'Marked as not done' : 'Marked as done',
      savingText: todo.isDone ? 'Marking as not done' : 'Marking as done',
      item: todo.title,
      savingRowId: todo.id,
    );
  }

  Future<void> _delete(BuildContext context) async {
    final todos = AppDataScope.of(context).todos;
    await saveWithToast(
      context,
      () async {
        await deleteTodo(todo.id);
        await todos.load();
      },
      done: 'To-do deleted',
      savingText: 'Deleting to-do',
      item: todo.title,
      savingRowId: todo.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dragIndex = this.dragIndex;
    return SavingRow(
      id: todo.id,
      child: Row(
        children: [
          Checkbox(value: todo.isDone, onChanged: (_) => _tick(context)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo.title,
                  style: AppTextStyles.body.copyWith(
                    color: todo.isDone
                        ? palette.mutedForeground
                        : palette.foreground,
                    decoration: todo.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (todo.details.isNotEmpty)
                  Text(
                    todo.details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
          // Its place, because the list is in the order you drag it
          if (dragIndex != null)
            Padding(
              padding: const EdgeInsets.only(left: AppSpace.sm),
              child: SoftChip('${dragIndex + 1}'),
            ),
          AppRowMenu(
            itemName: todo.title,
            onEdit: () => showFormSheet(
              context,
              title: 'Edit todo',
              form: TodoForm(todo: todo),
            ),
            onDelete: () => _delete(context),
          ),
          if (dragIndex != null)
            TodoDragHandle(index: dragIndex, title: todo.title),
        ],
      ),
    );
  }
}
