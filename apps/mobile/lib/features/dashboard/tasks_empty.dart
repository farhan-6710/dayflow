import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/features/dashboard/empty_slot.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:material_ui/material_ui.dart';

/// In place of the tasks and their tabs when no task is open.
class TasksEmpty extends StatelessWidget {
  const TasksEmpty({
    super.key,
    required this.isFirst,
    required this.isAllDone,
    required this.onAdd,
    required this.onOpenCalendar,
  });

  /// The user has no task at all, so the calendar is empty too.
  final bool isFirst;

  /// Today had tasks, and all of them are finished.
  final bool isAllDone;
  final VoidCallback onAdd;
  final VoidCallback onOpenCalendar;

  String get _hint {
    if (isFirst) return 'Like “Call a client at 3 PM”';
    if (isAllDone) return 'All done for today';
    return 'Nothing is planned';
  }

  @override
  Widget build(BuildContext context) => SectionCard(
    title: 'Tasks',
    summary: 'What to do, and when',
    footer: isFirst ? null : 'Open My Calendar',
    onFooter: onOpenCalendar,
    children: [
      EmptySlot(
        icon: AppIcons.tasks,
        title: isFirst ? 'Add your first task' : 'Add a task',
        hint: _hint,
        onTap: onAdd,
      ),
    ],
  );
}
