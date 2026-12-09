import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/todo_actions.dart';
import 'package:dayflow/features/dashboard/todo_row.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_section_header.dart';

/// Todos from Supabase: add, tick, edit, delete, and drag the handle to
/// reorder. Each change is saved, then toasted.
class TodoListCard extends StatelessWidget {
  const TodoListCard({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context).todos;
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
              onPressed: () => TodoActions.add(context),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          ListenableBuilder(
            listenable: Listenable.merge([
              data.items,
              data.loading,
              data.error,
            ]),
            builder: (context, _) {
              final todos = data.items.value;
              if (todos.isEmpty && data.loading.value) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpace.lg),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (data.error.value case final error? when todos.isEmpty) {
                return AppEmptyState(
                  icon: Icons.cloud_off_outlined,
                  title: 'Todos did not load',
                  message: error,
                );
              }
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
                onReorderItem: (from, to) =>
                    TodoActions.move(context, from, to),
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
