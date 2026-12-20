import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';

/// The handle that drags a todo to another place in the list.
class TodoDragHandle extends StatelessWidget {
  const TodoDragHandle({super.key, required this.index, required this.title});

  /// Its place in the list.
  final int index;
  final String title;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: Semantics(
      label: 'Drag to reorder $title',
      child: SizedBox.square(
        dimension: 40,
        child: Icon(
          Icons.drag_indicator_rounded,
          size: 18,
          color: context.palette.mutedForeground,
        ),
      ),
    ),
  );
}
