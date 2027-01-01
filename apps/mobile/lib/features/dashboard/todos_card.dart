import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/features/dashboard/empty_slot.dart';
import 'package:dayflow/features/dashboard/todo_form.dart';
import 'package:dayflow/features/dashboard/todo_row.dart';
import 'package:dayflow/models/todo.dart';
import 'package:dayflow/services/todo_service.dart';
import 'package:dayflow/utils/move_item.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The to-do list: the open ones, in the order they were dragged into. The
/// done ones show on request.
class TodosCard extends StatefulWidget {
  const TodosCard({super.key, required this.todos});

  final List<Todo> todos;

  @override
  State<TodosCard> createState() => _TodosCardState();
}

class _TodosCardState extends State<TodosCard> {
  bool _showDone = false;

  List<Todo> get _open => widget.todos.where((todo) => !todo.isDone).toList();
  List<Todo> get _done => widget.todos.where((todo) => todo.isDone).toList();

  void _add() =>
      showFormSheet(context, title: 'New todo', form: const TodoForm());

  /// Shows the new order at once, saves it, then loads the saved one.
  Future<void> _reorder(int from, int to) async {
    final query = AppDataScope.of(context).todos;
    final all = [...moveItem(_open, from, to), ..._done];
    query.setData(all);
    await saveWithToast(
      context,
      () => reorderTodos([for (final todo in all) todo.id]),
      done: 'Order saved',
    );
    await query.load();
  }

  @override
  Widget build(BuildContext context) {
    final open = _open;
    final done = _done;
    String? footer;
    if (done.isNotEmpty) {
      footer = _showDone ? 'Hide done' : 'Show ${done.length} done';
    }
    return SectionCard(
      title: 'To-do list',
      summary: open.isEmpty
          ? 'Quick things without a date'
          : '${open.length} to do, no date needed',
      trailing: open.isEmpty
          ? null
          : AppAddButton(label: 'New todo', onPressed: _add),
      footer: footer,
      onFooter: () => setState(() => _showDone = !_showDone),
      children: [
        if (open.isEmpty)
          EmptySlot(
            icon: AppIcons.todos,
            title: done.isEmpty ? 'Add your first to-do' : 'Add a to-do',
            hint: done.isEmpty ? 'Like “Buy printer paper”' : 'All done',
            onTap: _add,
          ),
        // The page scrolls, so the list sizes to its rows
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: _reorder,
          children: [
            for (final (index, todo) in open.indexed)
              TodoRow(key: ValueKey(todo.id), todo: todo, dragIndex: index),
          ],
        ),
        if (_showDone)
          for (final todo in done) TodoRow(key: ValueKey(todo.id), todo: todo),
      ],
    );
  }
}
