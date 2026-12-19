import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_activities/activity_row.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/widgets/app_empty_state.dart';

/// The tasks or the meetings of a project, earliest first.
class ActivityList extends StatelessWidget {
  const ActivityList({
    super.key,
    required this.activities,
    required this.canEdit,
    required this.onChanged,
  });

  final Iterable<ClientActivity> activities;
  final bool canEdit;

  /// Loads the activities again.
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return AppEmptyState(
        icon: Icons.inbox_outlined,
        title: 'Nothing here yet',
        message: canEdit
            ? 'Add one with the + button.'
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
            activity: activity,
            canEdit: canEdit,
            onChanged: onChanged,
          ),
        ],
      ],
    );
  }
}
