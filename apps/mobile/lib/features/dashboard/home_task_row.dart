import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/tasks/task_form.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/task_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/save_with_toast.dart';

/// One open task on Home: tick it when it is done, or tap it to edit.
class HomeTaskRow extends StatelessWidget {
  const HomeTaskRow({super.key, required this.task, required this.when});

  final Task task;

  /// On the right: its time, or its day when it is overdue.
  final String when;

  Future<void> _complete(BuildContext context) async {
    final tasks = AppDataScope.of(context).tasks;
    await saveWithToast(context, () async {
      await updateTask(task.withStatus(TaskStatus.done));
      await tasks.load();
    }, done: 'Marked as done');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: () => showFormSheet(
        context,
        title: 'Edit task',
        form: TaskForm(task: task, day: task.date ?? DateTime.now()),
      ),
      child: Row(
        children: [
          Checkbox(
            value: false,
            semanticLabel: task.title,
            onChanged: (_) => _complete(context),
          ),
          Expanded(
            child: Text(
              task.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(color: palette.foreground),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Padding(
            padding: const EdgeInsets.only(right: AppSpace.lg),
            child: Text(
              when,
              style: AppTextStyles.bodySmall.copyWith(
                color: palette.mutedForeground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
