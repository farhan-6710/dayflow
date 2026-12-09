import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/features/tasks/task_status_chip.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_row_menu.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/form_sheet.dart';

/// One task card: time range, title, status chip and the row menu.
class TaskListItem extends StatelessWidget {
  const TaskListItem({super.key, required this.task});

  Future<void> _edit(BuildContext context) async {
    final store = AppDataScope.of(context).tasks;
    final edited = await showFormSheet<Task>(
      context,
      title: 'Edit task',
      form: TaskForm(initial: task, day: task.date),
    );
    if (edited == null || !context.mounted) return;
    store.update(edited);
    showAppToast(context, 'Task updated');
  }

  void _delete(BuildContext context) {
    AppDataScope.of(context).tasks.remove(task.id);
    showAppToast(context, 'Task deleted');
  }

  final Task task;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.xs,
        AppSpace.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 76,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.xs,
              children: [
                Text(
                  task.start,
                  style: AppTextStyles.label.copyWith(
                    color: palette.foreground,
                  ),
                ),
                Text(
                  task.end,
                  style: AppTextStyles.label.copyWith(
                    color: palette.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.sm,
              children: [
                Text(
                  task.title,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: palette.foreground,
                  ),
                ),
                TaskStatusChip(status: task.status),
              ],
            ),
          ),
          AppRowMenu(
            itemName: task.title,
            onEdit: () => _edit(context),
            onDelete: () => _delete(context),
          ),
        ],
      ),
    );
  }
}
