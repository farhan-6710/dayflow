import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/features/tasks/task_status_color.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/task_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_row_menu.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';
import 'package:dayflow/widgets/status_chip.dart';

/// One task card: time range (an hour, as on web), title, status chip and
/// the row menu.
class TaskListItem extends StatelessWidget {
  const TaskListItem({super.key, required this.task});

  final Task task;

  Future<void> _delete(BuildContext context) async {
    final tasks = AppDataScope.of(context).tasks;
    await saveWithToast(context, () async {
      await deleteTask(task.id);
      await tasks.load();
    }, done: 'Task deleted');
  }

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
            width: 68,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.xs,
              children: [
                Text(
                  task.start ?? 'No time',
                  style: AppTextStyles.label.copyWith(
                    color: palette.foreground,
                  ),
                ),
                if (task.end case final end?)
                  Text(
                    end,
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
                StatusChip(
                  label: task.status.label,
                  color: taskStatusColor(task.status, palette),
                ),
              ],
            ),
          ),
          AppRowMenu(
            itemName: task.title,
            onEdit: () => showFormSheet(
              context,
              title: 'Edit task',
              form: TaskForm(task: task, day: task.date ?? DateTime.now()),
            ),
            onDelete: () => _delete(context),
          ),
        ],
      ),
    );
  }
}
