import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_urls.dart';
import 'package:dayflow/features/client_activities/activity_menu.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/status_chip.dart';
import 'package:dayflow/widgets/busy_area.dart';

/// One task or meeting: title, status and details, Join for an open meeting,
/// and the three dots when it can be changed.
class ActivityRow extends StatelessWidget {
  const ActivityRow({
    super.key,
    required this.side,
    required this.activity,
    required this.canEdit,
    required this.onChanged,
  });

  final ActivitySide side;
  final ClientActivity activity;
  final bool canEdit;

  /// Loads the activities again.
  final Future<void> Function() onChanged;

  /// The video call opens in the browser.
  Future<void> _join(BuildContext context) async {
    final opened = await SafeLink.open(AppUrls.meeting(activity.id));
    if (!opened && context.mounted) {
      showAppToast(context, "Couldn't open the meeting");
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return BusyArea(
      id: activity.id,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.md,
          AppSpace.xs,
          AppSpace.md,
        ),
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
                  StatusChip(
                    label: activity.status.label,
                    color: switch (activity.status) {
                      ActivityStatus.pending => palette.mutedForeground,
                      ActivityStatus.inProgress => palette.brand,
                      ActivityStatus.completed => palette.successText,
                    },
                  ),
                  Text(
                    activityDetails(activity, side),
                    style: AppTextStyles.caption.copyWith(
                      color: palette.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            if (activity is ActivityMeeting && activity.isOpen)
              TextButton.icon(
                onPressed: () => _join(context),
                icon: const Icon(Icons.videocam_outlined),
                label: Text('Join', semanticsLabel: 'Join ${activity.title}'),
              ),
            if (canEdit) ActivityMenu(activity: activity, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// The small text under a title: when, the priority or venue, and who raised it.
String activityDetails(ClientActivity activity, ActivitySide side) {
  final day = DateFormatters.weekdayMonthDay(activity.date);
  final details = switch (activity) {
    ActivityTask(:final time, :final priority) =>
      'Due $day, $time · ${priority.label} priority',
    ActivityMeeting(:final time, :final endTime, :final venue) =>
      '$day, $time to $endTime · ${venue.label}',
  };
  return [
    // Only a list across projects names them
    if (side.isClient && activity.projectName.isNotEmpty) activity.projectName,
    details,
    if (activity.isFromClient) 'Raised by ${side.isClient ? 'you' : 'client'}',
  ].join(' · ');
}
