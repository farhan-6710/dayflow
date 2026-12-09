import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/dashboard/todo_actions.dart';
import 'package:dayflow/models/todo.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_row_menu.dart';

/// One todo: drag handle, checkbox, title and details, and the row menu.
/// Rows after the first draw a line above themselves.
class TodoRow extends StatelessWidget {
  const TodoRow({super.key, required this.todo, required this.index});

  final Todo todo;

  /// Its place in the list, which the drag handle reports.
  final int index;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: index > 0
            ? Border(top: BorderSide(color: palette.border))
            : null,
      ),
      child: Row(
        children: [
          ReorderableDragStartListener(
            index: index,
            child: Semantics(
              label: 'Drag to reorder ${todo.title}',
              child: Icon(
                Icons.drag_indicator_rounded,
                size: 20,
                color: palette.mutedForeground,
              ),
            ),
          ),
          Checkbox(
            value: todo.done,
            activeColor: palette.primary,
            checkColor: palette.primaryForeground,
            onChanged: (_) => TodoActions.toggle(context, todo),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  todo.title,
                  style: AppTextStyles.body.copyWith(
                    color: todo.done
                        ? palette.mutedForeground
                        : palette.foreground,
                    decoration: todo.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (todo.details.isNotEmpty)
                  Text(
                    todo.details,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
          AppRowMenu(
            itemName: todo.title,
            onEdit: () => TodoActions.edit(context, todo),
            onDelete: () => TodoActions.delete(context, todo),
          ),
        ],
      ),
    );
  }
}
