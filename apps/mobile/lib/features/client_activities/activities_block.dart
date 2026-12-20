import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/client_activities/activity_chat.dart';
import 'package:dayflow/features/client_activities/activity_list.dart';
import 'package:dayflow/features/client_activities/activity_meeting_form.dart';
import 'package:dayflow/features/client_activities/activity_task_form.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/section_card.dart';
import 'package:dayflow/widgets/tab_reveal.dart';
import 'package:dayflow/widgets/underline_tabs.dart';

/// The tasks, meetings and chat of a client project, for its freelancer or its
/// client.
class ActivitiesBlock extends StatefulWidget {
  const ActivitiesBlock({
    super.key,
    this.side = ActivitySide.workspace,
    required this.projectId,
    required this.summary,
    this.canEdit = true,
    required this.activities,
  });

  final ActivitySide side;
  final String projectId;
  final String summary;

  /// An inactive project keeps its history but takes no new work.
  final bool canEdit;
  final Query<List<ClientActivity>> activities;

  @override
  State<ActivitiesBlock> createState() => _ActivitiesBlockState();
}

class _ActivitiesBlockState extends State<ActivitiesBlock> {
  static const _tabs = ['Tasks', 'Meetings', 'Chat'];
  String _tab = 'Tasks';
  void _add() {
    final projectId = widget.projectId;
    showFormSheet(
      context,
      title: _tab == 'Tasks' ? 'New task' : 'New meeting',
      form: _tab == 'Tasks'
          ? ActivityTaskForm(
              projectId: projectId,
              side: widget.side,
              onSaved: widget.activities.load,
            )
          : ActivityMeetingForm(
              projectId: projectId,
              side: widget.side,
              onSaved: widget.activities.load,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = widget.canEdit;
    return SectionCard(
      title: widget.side.isClient ? 'Activities' : 'Client activities',
      summary: widget.summary,
      // Keeps its height without the button, so the tabs never move
      trailing: SizedBox.square(
        dimension: AppSizes.tapTarget,
        child: canEdit && _tab != 'Chat'
            ? AppAddButton(
                label: _tab == 'Tasks' ? 'New task' : 'New meeting',
                onPressed: _add,
              )
            : null,
      ),
      children: [
        const Divider(),
        UnderlineTabs(
          labels: _tabs,
          selected: _tabs.indexOf(_tab),
          onSelect: (index) => setState(() => _tab = _tabs[index]),
        ),
        TabReveal(
          tab: _tab,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_tab == 'Chat')
                Padding(
                  padding: const EdgeInsets.all(AppSpace.md),
                  child: ActivityChat(
                    side: widget.side,
                    projectId: widget.projectId,
                    canEdit: canEdit,
                  ),
                )
              else
                LoadView(
                  queries: [widget.activities],
                  builder: (context) => ActivityList(
                    side: widget.side,
                    activities: _tab == 'Tasks'
                        ? widget.activities.data!.whereType<ActivityTask>()
                        : widget.activities.data!.whereType<ActivityMeeting>(),
                    canEdit: canEdit,
                    onChanged: widget.activities.load,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
