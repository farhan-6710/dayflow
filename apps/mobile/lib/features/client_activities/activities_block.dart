import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/client_activities/activity_actions.dart';
import 'package:dayflow/features/client_activities/activity_row.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_empty_state.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/underline_tabs.dart';

/// Client tasks, meetings and calls for a project or a client, as tabs.
/// Shared by the workspace pages and the client portal (as on web).
class ActivitiesBlock extends StatefulWidget {
  const ActivitiesBlock({
    super.key,
    required this.activities,
    required this.projects,
    this.canEdit = true,
    this.raisedBy = RaisedBy.workspace,
  });

  /// Every activity in scope; the tabs split them by kind.
  final List<ClientActivity> activities;

  /// Active projects new activities can go on; one means it is fixed.
  final List<Project> projects;

  /// False for an inactive client or project: everything is read-only.
  final bool canEdit;

  /// The client portal passes `client`: new items are client-raised, and
  /// only those stay editable.
  final RaisedBy raisedBy;

  @override
  State<ActivitiesBlock> createState() => _ActivitiesBlockState();
}

class _ActivitiesBlockState extends State<ActivitiesBlock> {
  ActivityKind _kind = ActivityKind.task;

  bool _canEditRow(ClientActivity activity) =>
      widget.canEdit &&
      (widget.raisedBy == RaisedBy.workspace ||
          activity.raisedBy == RaisedBy.client);

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final rows = widget.activities.where((a) => a.kind == _kind).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final canAdd = widget.canEdit && widget.projects.isNotEmpty;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        children: [
          AppSectionHeader(
            title: 'Client Activities',
            trailing: canAdd
                ? AppIconButton(
                    icon: Icons.add_rounded,
                    label: 'New ${_kind.singular.toLowerCase()}',
                    onPressed: () => ActivityActions.add(
                      context,
                      kind: _kind,
                      projects: widget.projects,
                      raisedBy: widget.raisedBy,
                    ),
                  )
                : null,
          ),
          UnderlineTabs(
            labels: [for (final kind in ActivityKind.values) kind.label],
            selected: _kind.index,
            onSelect: (index) =>
                setState(() => _kind = ActivityKind.values[index]),
          ),
          if (rows.isEmpty)
            AppEmptyState(
              icon: Icons.inbox_outlined,
              title: 'No ${_kind.label.toLowerCase()} yet',
              message: canAdd
                  ? 'Add one with the + button.'
                  : 'Nothing has been added here.',
            ),
          for (final (index, activity) in rows.indexed) ...[
            if (index > 0) const Divider(),
            ActivityRow(
              key: ValueKey(activity.id),
              activity: activity,
              projectName:
                  data.projects.byId(activity.projectId)?.name ?? 'Project',
              projects: widget.projects,
              canEdit: _canEditRow(activity),
            ),
          ],
        ],
      ),
    );
  }
}
