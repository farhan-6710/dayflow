import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/client_activities/activity_chat.dart';
import 'package:dayflow/features/client_activities/activity_list.dart';
import 'package:dayflow/features/client_activities/activity_meeting_form.dart';
import 'package:dayflow/features/client_activities/activity_task_form.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/forms/form_sheet.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/tabs/tab_fade_in.dart';
import 'package:dayflow/widgets/tabs/underline_tabs.dart';
import 'package:material_ui/material_ui.dart';

/// The tasks, meetings and chat of a client project, for its freelancer or its
/// client.
class ActivitiesSection extends StatefulWidget {
  const ActivitiesSection({
    super.key,
    this.side = AppPortal.workspace,
    required this.projectId,
    required this.summary,
    this.canEdit = true,
    required this.activities,
  });

  final AppPortal side;
  final String projectId;
  final String summary;

  /// An inactive project keeps its history but takes no new work.
  final bool canEdit;
  final Query<List<ClientActivity>> activities;

  @override
  State<ActivitiesSection> createState() => _ActivitiesSectionState();
}

class _ActivitiesSectionState extends State<ActivitiesSection> {
  static const _tabs = ['Tasks', 'Meetings', 'Chat'];
  String _tab = 'Tasks';

  bool get _isTasks => _tab == 'Tasks';
  String get _addLabel => _isTasks ? 'New task' : 'New meeting';

  void _add() => showFormSheet(
    context,
    title: _addLabel,
    form: _isTasks
        ? ActivityTaskForm(
            projectId: widget.projectId,
            side: widget.side,
            onSaved: widget.activities.load,
          )
        : ActivityMeetingForm(
            projectId: widget.projectId,
            side: widget.side,
            onSaved: widget.activities.load,
          ),
  );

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
            ? AppAddButton(label: _addLabel, onPressed: _add)
            : null,
      ),
      children: [
        const Divider(),
        UnderlineTabs(
          labels: _tabs,
          selected: _tabs.indexOf(_tab),
          onSelect: (index) => setState(() => _tab = _tabs[index]),
        ),
        TabFadeIn(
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
                    activities: _isTasks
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
