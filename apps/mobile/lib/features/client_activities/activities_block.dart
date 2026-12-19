import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/client_activities/activity_chat.dart';
import 'package:dayflow/features/client_activities/activity_list.dart';
import 'package:dayflow/features/client_activities/activity_meeting_form.dart';
import 'package:dayflow/features/client_activities/activity_task_form.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/form_sheet.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/section_card.dart';
import 'package:dayflow/widgets/underline_tabs.dart';

/// The Activities tab of a client project: tasks, meetings and the chat.
class ActivitiesBlock extends StatefulWidget {
  const ActivitiesBlock({
    super.key,
    required this.project,
    required this.activities,
  });

  final Project project;
  final Query<List<ClientActivity>> activities;

  @override
  State<ActivitiesBlock> createState() => _ActivitiesBlockState();
}

class _ActivitiesBlockState extends State<ActivitiesBlock> {
  static const _tabs = ['Tasks', 'Meetings', 'Chat'];
  String _tab = 'Tasks';
  void _add() {
    final projectId = widget.project.id;
    showFormSheet(
      context,
      title: _tab == 'Tasks' ? 'New task' : 'New meeting',
      form: _tab == 'Tasks'
          ? ActivityTaskForm(
              projectId: projectId,
              onSaved: widget.activities.load,
            )
          : ActivityMeetingForm(
              projectId: projectId,
              onSaved: widget.activities.load,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // An inactive project keeps its history but takes no new work
    final canEdit = widget.project.isActive;
    return SectionCard(
      title: 'Client activities',
      summary: canEdit
          ? 'Work for ${widget.project.clientName}'
          : 'Read-only while the project is inactive',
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
        if (_tab == 'Chat')
          Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: ActivityChat(projectId: widget.project.id, canEdit: canEdit),
          )
        else
          LoadView(
            queries: [widget.activities],
            builder: (context) => ActivityList(
              activities: _tab == 'Tasks'
                  ? widget.activities.data!.whereType<ActivityTask>()
                  : widget.activities.data!.whereType<ActivityMeeting>(),
              canEdit: canEdit,
              onChanged: widget.activities.load,
            ),
          ),
      ],
    );
  }
}
