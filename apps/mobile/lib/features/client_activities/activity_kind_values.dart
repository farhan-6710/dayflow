import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// The values of the kind-specific fields, owned by the activity form.
class ActivityKindValues {
  ActivityKindValues.from(ClientActivity? activity)
    : date = activity?.date ?? DateFormatters.dayOf(DateTime.now()),
      time = TextEditingController(text: activity?.time ?? '10:00 AM'),
      endTime = TextEditingController(
        text: activity is ActivityMeeting ? activity.endTime : '11:00 AM',
      ),
      priority = activity is ActivityTask
          ? activity.priority
          : ActivityPriority.medium,
      venue = activity is ActivityMeeting
          ? activity.venue
          : MeetingVenue.online,
      _meeting = activity is ActivityMeeting ? activity : null {
    dateText.text = DateFormatters.fullDay(date);
  }

  DateTime date;
  final dateText = TextEditingController();
  final TextEditingController time;
  final TextEditingController endTime;
  ActivityPriority priority;
  MeetingVenue venue;

  /// The meeting being edited, or null.
  final ActivityMeeting? _meeting;

  /// The form has one date. A meeting over several days, made on web, keeps
  /// its end date as long as its start stays.
  DateTime get endDate {
    final meeting = _meeting;
    return meeting != null && DateFormatters.sameDay(meeting.date, date)
        ? meeting.endDate
        : date;
  }

  bool get endsSameDay => DateFormatters.sameDay(date, endDate);

  void dispose() {
    dateText.dispose();
    time.dispose();
    endTime.dispose();
  }
}
