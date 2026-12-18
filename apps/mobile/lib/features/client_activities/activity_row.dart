import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_urls.dart';
import 'package:dayflow/features/client_activities/activity_actions.dart';
import 'package:dayflow/features/client_activities/activity_meta.dart';
import 'package:dayflow/features/client_activities/activity_status_badge.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:dayflow/widgets/app_row_menu.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// One activity: title, status, who raised it and its details, Join for an
/// open meeting, and the row menu (Edit, Mark completed or Reopen, Delete) when it is editable.
class ActivityRow extends StatelessWidget {
  const ActivityRow({
    super.key,
    required this.activity,
    required this.projects,
    required this.canEdit,
    required this.side,
  });

  final ClientActivity activity;

  /// The projects on this page, for the name.
  final List<ActivityProject> projects;
  final bool canEdit;

  /// Who is looking at it.
  final RaisedBy side;

  /// Null when the page shows one project, or it is no longer active.
  String? get _projectName => projects.length < 2
      ? null
      : projects.where((p) => p.id == activity.projectId).firstOrNull?.name;

  Future<void> _join(BuildContext context) async {
    final opened = await SafeLink.open(AppUrls.meeting(activity.id));
    if (!opened && context.mounted) {
      showAppToast(context, "Couldn't open the meeting");
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final done = activity.status == ActivityStatus.completed;
    final meta = [
      ...activityMeta(activity, _projectName),
      if (activity.raisedBy == RaisedBy.client)
        side == RaisedBy.client ? 'Raised by you' : 'Raised by client',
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
          // The video call opens in the browser.
          if (activity is ActivityMeeting && !done)
            TextButton.icon(
              onPressed: () => _join(context),
              icon: const Icon(Icons.videocam_outlined),
              label: Text('Join', semanticsLabel: 'Join ${activity.title}'),
            ),
          if (canEdit)
            AppRowMenu(
              itemName: activity.title,
              onEdit: () => ActivityActions.edit(context, activity, side),
              onDelete: () => ActivityActions.delete(context, activity, side),
              extra: [
                (
                  label: done ? 'Reopen' : 'Mark completed',
                  icon: done
                      ? Icons.replay_rounded
                      : Icons.check_circle_outline_rounded,
                  onSelected: () =>
                      ActivityActions.toggleDone(context, activity, side),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
