import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/todo_form.dart';
import 'package:dayflow/features/dashboard/todo_row.dart';
import 'package:dayflow/models/todo.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// Todos: add, tick, edit, delete, and drag the handle to reorder.
class TodoListCard extends StatelessWidget {
  const TodoListCard({super.key});

  Future<void> _add(BuildContext context) async {
    final store = AppDataScope.of(context).todos;
    final todo = await showFormSheet<Todo>(
      context,
      title: 'New todo',
      form: const TodoForm(),
    );
    if (todo == null || !context.mounted) return;
    store.add(todo);
    showAppToast(context, 'Todo added');
  }

  @override
  Widget build(BuildContext context) {
    final store = AppDataScope.of(context).todos;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(
            title: 'Todo list',
            trailing: AppIconButton(
              icon: Icons.add_rounded,
              label: 'New todo',
              onPressed: () => _add(context),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          ValueListenableBuilder(
            valueListenable: store,
            builder: (context, todos, _) {
              if (todos.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.checklist_rounded,
                  title: 'No todos',
                  message: 'Add one with the + button.',
                );
              }
              // The page scrolls, so the list sizes to its rows and never scrolls itself.
              return ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorderItem: store.move,
                children: [
                  for (final (index, todo) in todos.indexed)
                    TodoRow(key: ValueKey(todo.id), todo: todo, index: index),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
