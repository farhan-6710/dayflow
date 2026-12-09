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
      durationMinutes = activity is ActivityCall
          ? activity.durationMinutes
          : 30 {
    dateText.text = DateFormatters.fullDay(date);
  }

  DateTime date;
  final dateText = TextEditingController();
  final TextEditingController time;
  final TextEditingController endTime;
  ActivityPriority priority;
  MeetingVenue venue;
  int durationMinutes;

  void dispose() {
    dateText.dispose();
    time.dispose();
    endTime.dispose();
  }
}
