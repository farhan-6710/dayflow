import 'package:dayflow/features/client_activities/activity_menu.dart';
import 'package:dayflow/models/activity_options.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:dayflow/widgets/saving_row.dart';
import 'package:dayflow/widgets/status_chip.dart';
import 'package:dayflow/widgets/toast/app_toast.dart';
import 'package:material_ui/material_ui.dart';

/// One task or meeting: title, status and details, Join for an open meeting
/// with a Google Meet link, and the three dots when it can be changed.
class ActivityRow extends StatelessWidget {
  const ActivityRow({
    super.key,
    required this.side,
    required this.activity,
    required this.canEdit,
    required this.onChanged,
  });

  final AppPortal side;
  final ClientActivity activity;
  final bool canEdit;

  /// Loads the activities again.
  final Future<void> Function() onChanged;

  /// The Google Meet link of a meeting that is still open.
  String? get _joinLink {
    final activity = this.activity;
    if (activity is! ActivityMeeting || !activity.isOpen) return null;
    return activity.meetLink;
  }

  /// Google Meet opens in its app or the browser.
  Future<void> _join(BuildContext context, String link) async {
    final opened = await SafeLink.open(link);
    if (!opened && context.mounted) {
      showAppToast(context, "Couldn't open the meeting");
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final joinLink = _joinLink;
    return SavingRow(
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
            if (joinLink != null)
              TextButton.icon(
                onPressed: () => _join(context, joinLink),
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
String activityDetails(ClientActivity activity, AppPortal side) {
  final day = DateFormatters.weekdayMonthDay(activity.date);
  final details = switch (activity) {
    ActivityTask() =>
      'Due $day, ${activity.time} · ${activity.priority.label} priority',
    ActivityMeeting() =>
      '$day, ${activity.time} to ${activity.endTime} · ${activity.venue.label}',
  };
  return [
    // Only a list across projects names them
    if (side.isClient && activity.projectName.isNotEmpty) activity.projectName,
    details,
    if (activity.isFromClient) 'Raised by ${side.isClient ? 'you' : 'client'}',
  ].join(' · ');
}
