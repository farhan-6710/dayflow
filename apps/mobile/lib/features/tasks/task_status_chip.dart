import 'package:material_ui/material_ui.dart';

import 'package:dayflow/widgets/status_colors.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// An outlined chip with a coloured dot and the status name.
class TaskStatusChip extends StatelessWidget {
  const TaskStatusChip({super.key, required this.status});

  final TaskStatus status;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDone = status == TaskStatus.done;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: taskStatusColor(status, palette),
              shape: BoxShape.circle,
            ),
          ),
          Text(
            status.label,
            style: AppTextStyles.caption.copyWith(
              color: isDone ? palette.successText : palette.foreground,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
