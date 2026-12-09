import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/analytics/analytics_stats.dart';
import 'package:dayflow/models/metric.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/bar_list.dart';
import 'package:dayflow/widgets/detail_scaffold.dart';
import 'package:dayflow/widgets/metric_grid.dart';
import 'package:dayflow/widgets/status_colors.dart';

/// How tasks are moving, and where notes live: four totals, tasks by
/// status and notes per project.
class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final palette = context.palette;
    return ListenableBuilder(
      listenable: Listenable.merge([
        data.tasks.items,
        data.notes,
        data.projects,
      ]),
      builder: (context, _) {
        final tasks = data.tasks.items.value;
        final totals = taskTotals(tasks);
        final byStatus = tasksByStatus(tasks);
        return DetailScaffold(
          title: 'Analytics',
          children: [
            MetricGrid(
              items: [
                Metric(
                  label: 'Total tasks',
                  value: '${totals.total}',
                  icon: Icons.checklist_rounded,
                ),
                Metric(
                  label: 'Completed',
                  value: '${totals.completed}/${totals.total}',
                  icon: Icons.check_circle_outline_rounded,
                  tone: MetricTone.amber,
                ),
                Metric(
                  label: 'Completion rate',
                  value: '${totals.rate}%',
                  icon: Icons.pie_chart_outline_rounded,
                ),
                Metric(
                  label: 'Total notes',
                  value: '${data.notes.value.length}',
                  icon: Icons.note_alt_outlined,
                  tone: MetricTone.warm,
                ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            BarList(
              title: 'Tasks by status',
              emptyTitle: 'No tasks yet',
              emptyMessage: 'Add tasks in the Tasks Calendar to see this.',
              bars: [
                for (final status in TaskStatus.values)
                  (
                    label: status.label,
                    value: byStatus[status]!,
                    color: taskStatusColor(status, palette),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            BarList(
              title: 'Notes per project',
              emptyTitle: 'No notes yet',
              emptyMessage: 'Notes you add to projects are counted here.',
              bars: [
                for (final (project, count) in notesPerProject(
                  data.notes.value,
                  data.projects.value,
                ))
                  (label: project.name, value: count, color: project.color),
              ],
            ),
          ],
        );
      },
    );
  }
}
