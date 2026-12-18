part of 'client_activity.dart';

/// A client task, due at [date] and [time].
class ActivityTask extends ClientActivity {
  const ActivityTask({
    required super.id,
    required super.projectId,
    required super.title,
    required super.date,
    required super.time,
    super.description,
    super.status,
    super.raisedBy,
    this.priority = ActivityPriority.medium,
  });

  final ActivityPriority priority;

  @override
  ActivityTask withStatus(ActivityStatus status) => ActivityTask(
    id: id,
    projectId: projectId,
    title: title,
    date: date,
    time: time,
    description: description,
    status: status,
    raisedBy: raisedBy,
    priority: priority,
  );
}

/// A meeting from [date] and [time] to [endDate] and [endTime], at a [venue].
class ActivityMeeting extends ClientActivity {
  const ActivityMeeting({
    required super.id,
    required super.projectId,
    required super.title,
    required super.date,
    required super.time,
    required this.endDate,
    required this.endTime,
    super.description,
    super.status,
    super.raisedBy,
    this.venue = MeetingVenue.online,
  });

  final DateTime endDate;
  final String endTime;
  final MeetingVenue venue;

  @override
  ActivityMeeting withStatus(ActivityStatus status) => ActivityMeeting(
    id: id,
    projectId: projectId,
    title: title,
    date: date,
    time: time,
    endDate: endDate,
    endTime: endTime,
    description: description,
    status: status,
    raisedBy: raisedBy,
    venue: venue,
  );
}
