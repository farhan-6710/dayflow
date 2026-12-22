import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/utils/time_text.dart';

/// Why a meeting can't end at [end], or null when it can. Only checked when it
/// starts and ends on the same day.
String? meetingEndProblem(String start, String? end, {required bool isOneDay}) {
  if (!isOneDay) return null;
  final isAfter = TimeText.minutesOf(end ?? '') > TimeText.minutesOf(start);
  return isAfter ? null : 'End must be after start';
}

/// The toast's line while the server makes an online meeting's Google Meet link.
const meetLinkWait =
    'Your meeting link is being prepared. This might take a minute...';

/// The last day of [old] on [date]. A meeting over several days, made on web,
/// keeps its last day while its first day stays the same.
DateTime meetingEndDate(ActivityMeeting? old, DateTime date) {
  final isSameStart = old != null && old.date == date;
  return isSameStart ? old.endDate : date;
}
