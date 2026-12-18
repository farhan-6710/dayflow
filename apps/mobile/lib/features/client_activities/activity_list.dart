import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_activities/activity_row.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/widgets/app_empty_state.dart';

/// The tasks or the meetings, earliest first.
class ActivityList extends StatelessWidget {
  const ActivityList({
    super.key,
    required this.kind,
    required this.activities,
    required this.projects,
    required this.canEdit,
    required this.side,
  });

  final ActivityKind kind;
  final List<ClientActivity> activities;
  final List<ActivityProject> projects;
  final bool canEdit;

  /// Who is looking. A client changes only what they raised themselves.
  final RaisedBy side;

  bool _canEditRow(ClientActivity activity) =>
      canEdit &&
      (side == RaisedBy.workspace || activity.raisedBy == RaisedBy.client);

  @override
  Widget build(BuildContext context) {
    final rows = activities.where((a) => a.kind == kind).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (rows.isEmpty) {
      return AppEmptyState(
        icon: Icons.inbox_outlined,
        title: 'No ${kind.label.toLowerCase()} yet',
        message: canEdit && projects.isNotEmpty
            ? 'Add one with the + button.'
            : 'Nothing has been added here.',
      );
    }
    return Column(
      children: [
        for (final (index, activity) in rows.indexed) ...[
          if (index > 0) const Divider(),
          ActivityRow(
            key: ValueKey(activity.id),
            activity: activity,
            projects: projects,
            canEdit: _canEditRow(activity),
            side: side,
          ),
        ],
      ],
    );
  }
}
