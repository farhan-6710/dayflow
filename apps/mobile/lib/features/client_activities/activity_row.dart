import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_activities/activity_actions.dart';
import 'package:dayflow/features/client_activities/activity_meta.dart';
import 'package:dayflow/features/client_activities/activity_status_badge.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_row_menu.dart';

/// One activity: title, status, who raised it and its details, with the
/// row menu (Edit, Mark completed or Reopen, Delete) when it is editable.
class ActivityRow extends StatelessWidget {
  const ActivityRow({
    super.key,
    required this.activity,
    required this.projectName,
    required this.projects,
    required this.canEdit,
  });

  final ClientActivity activity;
  final String projectName;

  /// The projects the edit form may move it between.
  final List<Project> projects;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final done = activity.status == ActivityStatus.completed;
    final meta = [
      ...activityMeta(activity, projectName),
      if (activity.raisedBy == RaisedBy.client) 'Raised by client',
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.xs,
              children: [
                Text(
                  activity.title,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: palette.foreground,
                  ),
                ),
                ActivityStatusBadge(status: activity.status),
                Text(
                  meta.join(' · '),
                  style: AppTextStyles.caption.copyWith(
                    color: palette.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          if (canEdit)
            AppRowMenu(
              itemName: activity.title,
              onEdit: () => ActivityActions.edit(context, activity, projects),
              onDelete: () => ActivityActions.delete(context, activity),
              extra: [
                (
                  label: done ? 'Reopen' : 'Mark completed',
                  icon: done
                      ? Icons.replay_rounded
                      : Icons.check_circle_outline_rounded,
                  onSelected: () =>
                      ActivityActions.toggleDone(context, activity),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
