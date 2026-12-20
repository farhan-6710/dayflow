import 'package:dayflow/utils/time_text.dart';

/// Why a meeting can't end at [end], or null when it can. Only checked when it
/// starts and ends on the same day.
String? meetingEndProblem(String start, String end, {required bool isOneDay}) =>
    isOneDay && TimeText.minutesOf(end) <= TimeText.minutesOf(start)
    ? 'End must be after start'
    : null;
