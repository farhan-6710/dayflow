import 'package:dayflow/features/client_activities/meeting_end_rules.dart';
import 'package:dayflow/models/activity_options.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/widgets/forms/app_dropdown_field.dart';
import 'package:dayflow/widgets/forms/app_text_field.dart';
import 'package:dayflow/widgets/forms/date_field.dart';
import 'package:dayflow/widgets/forms/sheet_form.dart';
import 'package:dayflow/widgets/forms/time_field.dart';
import 'package:material_ui/material_ui.dart';

/// Adds or edits a client meeting. An online one gets a Google Meet link.
class ActivityMeetingForm extends StatefulWidget {
  const ActivityMeetingForm({
    super.key,
    required this.projectId,
    this.side = AppPortal.workspace,
    this.meeting,
    required this.onSaved,
  });

  final String projectId;
  final AppPortal side;
  final ActivityMeeting? meeting;
  final Future<void> Function() onSaved;

  @override
  State<ActivityMeetingForm> createState() => _ActivityMeetingFormState();
}

class _ActivityMeetingFormState extends State<ActivityMeetingForm> {
  late final ActivityMeeting? _old = widget.meeting;
  late final _title = TextEditingController(text: _old?.title);
  late final _description = TextEditingController(text: _old?.description);
  late DateTime _date = _old?.date ?? DateUtils.dateOnly(DateTime.now());
  late final _start = TextEditingController(text: _old?.time ?? '10:00 AM');
  late final _end = TextEditingController(text: _old?.endTime ?? '11:00 AM');
  late ActivityStatus _status = _old?.status ?? ActivityStatus.pending;
  late MeetingVenue _venue = _old?.venue ?? MeetingVenue.online;

  DateTime get _endDate => meetingEndDate(_old, _date);

  @override
  void dispose() {
    for (final field in [_title, _description, _start, _end]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<String> _save() async {
    final isNew = _old == null;
    final meeting = ActivityMeeting(
      id: _old?.id ?? '',
      projectId: widget.projectId,
      isFromClient: widget.side.isClient,
      title: _title.text.trim(),
      description: _description.text.trim(),
      status: _status,
      date: _date,
      time: _start.text,
      endDate: _endDate,
      endTime: _end.text,
      venue: _venue,
    );
    if (isNew) {
      await createActivity(meeting);
    } else {
      await updateActivity(meeting);
    }
    await widget.onSaved();
    return isNew ? 'Meeting added' : 'Meeting updated';
  }

  @override
  Widget build(BuildContext context) {
    final link = _old?.meetLink;
    final makesLink = _venue == MeetingVenue.online && link == null;
    return SheetForm(
      itemName: 'meeting',
      isNew: _old == null,
      onSave: _save,
      savingNote: makesLink ? meetLinkWait : null,
      fields: [
        AppTextField(
          label: 'Title',
          controller: _title,
          validator: requiredField('Title'),
        ),
        AppTextField(label: 'Description (optional)', controller: _description),
        AppDropdownField<ActivityStatus>(
          label: 'Status',
          value: _status,
          options: [for (final s in ActivityStatus.values) (s, s.label)],
          onChanged: (status) => setState(() => _status = status),
        ),
        DateField(
          label: 'Date',
          date: _date,
          onChanged: (date) => setState(() => _date = date),
        ),
        TimeField(label: 'Start time', controller: _start),
        TimeField(
          label: 'End time',
          controller: _end,
          validator: (end) =>
              meetingEndProblem(_start.text, end, isOneDay: _endDate == _date),
        ),
        AppDropdownField<MeetingVenue>(
          label: 'Venue',
          value: _venue,
          options: [for (final v in MeetingVenue.values) (v, v.label)],
          onChanged: (venue) => setState(() => _venue = venue),
        ),
        if (link != null) SelectableText('Google Meet: $link'),
      ],
    );
  }
}
