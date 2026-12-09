import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/tasks/task_actions.dart';
import 'package:dayflow/features/tasks/task_status_chip.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_row_menu.dart';

/// One task card: time range (an hour, as on web), title, status chip and
/// the row menu.
class TaskListItem extends StatelessWidget {
  const TaskListItem({super.key, required this.task});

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
                TaskStatusChip(status: task.status),
              ],
            ),
          ),
          AppRowMenu(
            itemName: task.title,
            onEdit: () => TaskActions.edit(context, task),
            onDelete: () => TaskActions.delete(context, task),
          ),
        ],
      ),
    );
  }
}
