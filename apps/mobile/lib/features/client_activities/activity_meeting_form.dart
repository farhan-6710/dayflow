import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/app_dropdown_field.dart';
import 'package:dayflow/widgets/app_text_field.dart';
import 'package:dayflow/widgets/picker_fields.dart';
import 'package:dayflow/widgets/sheet_form.dart';

/// Adds a client meeting to a project, or edits [meeting].
class ActivityMeetingForm extends StatefulWidget {
  const ActivityMeetingForm({
    super.key,
    required this.projectId,
    this.meeting,
    required this.onSaved,
  });

  final String projectId;
  final ActivityMeeting? meeting;

  /// Loads the activities again.
  final Future<void> Function() onSaved;

  @override
  State<ActivityMeetingForm> createState() => _ActivityMeetingFormState();
}

class _ActivityMeetingFormState extends State<ActivityMeetingForm> {
  late final ActivityMeeting? _old = widget.meeting;
  late final _title = TextEditingController(text: _old?.title);
  late final _description = TextEditingController(text: _old?.description);
  late DateTime _date = _old?.date ?? DateFormatters.dayOf(DateTime.now());
  late final _dateText = TextEditingController(
    text: DateFormatters.fullDay(_date),
  );
  late final _start = TextEditingController(text: _old?.time ?? '10:00 AM');
  late final _end = TextEditingController(text: _old?.endTime ?? '11:00 AM');
  late ActivityStatus _status = _old?.status ?? ActivityStatus.pending;
  late MeetingVenue _venue = _old?.venue ?? MeetingVenue.online;

  /// A meeting over several days, made on web, keeps its last day
  DateTime get _endDate {
    final old = _old;
    return old != null && old.date == _date ? old.endDate : _date;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _dateText.dispose();
    _start.dispose();
    _end.dispose();
    super.dispose();
  }

  String? _validateEnd(String? end) {
    final start = TimeText.minutesOf(_start.text);
    return _endDate == _date && TimeText.minutesOf(end ?? '') <= start
        ? 'End must be after start'
        : null;
  }

  Future<String> _save() async {
    final isNew = _old == null;
    final meeting = ActivityMeeting(
      id: _old?.id ?? '',
      projectId: widget.projectId,
      title: _title.text.trim(),
      description: _description.text.trim(),
      status: _status,
      date: _date,
      time: _start.text,
      endDate: _endDate,
      endTime: _end.text,
      venue: _venue,
    );
    await (isNew ? createActivity(meeting) : updateActivity(meeting));
    await widget.onSaved();
    return isNew ? 'Meeting added' : 'Meeting updated';
  }

  @override
  Widget build(BuildContext context) {
    return SheetForm(
      onSave: _save,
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
          controller: _dateText,
          onChanged: (date) => _date = date,
        ),
        TimeField(label: 'Start time', controller: _start),
        TimeField(label: 'End time', controller: _end, validator: _validateEnd),
        AppDropdownField<MeetingVenue>(
          label: 'Venue',
          value: _venue,
          options: [for (final v in MeetingVenue.values) (v, v.label)],
          onChanged: (venue) => setState(() => _venue = venue),
        ),
      ],
    );
  }
}
