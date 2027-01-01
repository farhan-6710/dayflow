import 'package:dayflow/features/client_activities/activity_row.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/widgets/cards/section_empty.dart';
import 'package:material_ui/material_ui.dart';

/// Tasks or meetings, earliest first.
class ActivityList extends StatelessWidget {
  const ActivityList({
    super.key,
    required this.side,
    required this.activities,
    required this.canEdit,
    required this.onChanged,
  });

  final AppPortal side;
  final Iterable<ClientActivity> activities;
  final bool canEdit;

  /// Loads the activities again.
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return SectionEmpty(
        canEdit
            ? 'Nothing here yet. Add one with the + button.'
            : 'Nothing has been added here.',
      );
    }
    final sorted = [...activities]..sort((a, b) => a.date.compareTo(b.date));
    return Column(
      children: [
        for (final (index, activity) in sorted.indexed) ...[
          if (index > 0) const Divider(),
          ActivityRow(
            key: ValueKey(activity.id),
            side: side,
            activity: activity,
            // A client only changes what they raised themselves
            canEdit: canEdit && (!side.isClient || activity.isFromClient),
            onChanged: onChanged,
          ),
        ],
      ],
    );
  }
}
