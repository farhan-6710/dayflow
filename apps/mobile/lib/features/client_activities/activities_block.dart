import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_activities/activity_actions.dart';
import 'package:dayflow/features/client_activities/activity_chat_tab.dart';
import 'package:dayflow/features/client_activities/activity_list.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/app_section_header.dart';
import 'package:dayflow/widgets/underline_tabs.dart';

/// Tasks, meetings and the chat with a client, as tabs. Shared by the
/// workspace pages and the client portal (as on web).
class ActivitiesBlock extends StatefulWidget {
  const ActivitiesBlock({
    super.key,
    required this.activities,
    required this.projects,
    this.canEdit = true,
    this.raisedBy = RaisedBy.workspace,
  });

  /// Every task and meeting in scope; the tabs split them.
  final List<ClientActivity> activities;

  /// The projects new activities can go on, and whose chats open here.
  final List<ActivityProject> projects;

  /// False for an inactive client or project: everything is read-only.
  final bool canEdit;

  /// The client portal passes `client`: new items are client-raised, and
  /// only those stay editable.
  final RaisedBy raisedBy;

  @override
  State<ActivitiesBlock> createState() => _ActivitiesBlockState();
}

class _ActivitiesBlockState extends State<ActivitiesBlock> {
  /// The tabs: every [ActivityKind], then the chat.
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    // Null on the chat tab.
    final kind = ActivityKind.values.elementAtOrNull(_tab);
    final canAdd = widget.canEdit && widget.projects.isNotEmpty;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        spacing: AppSpace.sm,
        children: [
          // Keeps its height without the button, so the tabs never move.
          SizedBox(
            height: AppSizes.tapTarget,
            child: AppSectionHeader(
              title: widget.raisedBy == RaisedBy.client
                  ? 'Activities'
                  : 'Client Activities',
              trailing: canAdd && kind != null
                  ? AppIconButton(
                      icon: Icons.add_rounded,
                      label: 'New ${kind.singular.toLowerCase()}',
                      onPressed: () => ActivityActions.add(
                        context,
                        kind: kind,
                        projects: widget.projects,
                        raisedBy: widget.raisedBy,
                      ),
                    )
                  : null,
            ),
          ),
          UnderlineTabs(
            labels: [for (final k in ActivityKind.values) k.label, 'Chat'],
            selected: _tab,
            onSelect: (index) => setState(() => _tab = index),
          ),
          if (kind == null)
            ActivityChatTab(
              projects: widget.projects,
              side: widget.raisedBy,
              canEdit: widget.canEdit,
            )
          else
            ActivityList(
              kind: kind,
              activities: widget.activities,
              projects: widget.projects,
              canEdit: widget.canEdit,
              side: widget.raisedBy,
            ),
        ],
      ),
    );
  }
}
