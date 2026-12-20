import 'package:dayflow/models/activity_options.dart';
import 'package:dayflow/utils/date_formatters.dart';

export 'package:dayflow/models/activity_options.dart';
export 'package:dayflow/models/activity_side.dart';

/// What a client task and a meeting share. Times are text, such as "10:00 AM".
sealed class ClientActivity {
  const ClientActivity({
    required this.id,
    required this.projectId,
    required this.title,
    required this.description,
    required this.status,
    required this.date,
    required this.time,
    this.isFromClient = false,
    this.projectName = '',
  });

  ClientActivity._fromJson(Map<String, dynamic> json, String prefix)
    : id = json['id'] as String,
      projectId = json['project_id'] as String,
      title = json['title'] as String,
      description = json['description'] as String? ?? '',
      status = ActivityStatus.from(json['status'] as String),
      date = DateTime.parse(json['${prefix}_date'] as String),
      time = json['${prefix}_time'] as String,
      isFromClient = json['raised_by'] == 'client',
      projectName = json['project_name'] as String? ?? '';

  final String id;
  final String projectId;
  final String title;
  final String description;
  final ActivityStatus status;

  /// When a task is due, or a meeting starts.
  final DateTime date;
  final String time;

  /// Added by the client, in the client portal.
  final bool isFromClient;
  final String projectName;
  bool get isOpen => status != ActivityStatus.completed;

  Map<String, dynamic> toJson() => {
    'project_id': projectId,
    'raised_by': isFromClient ? 'client' : 'workspace',
    'title': title,
    'description': description.isEmpty ? null : description,
    'status': status.value,
  };
}

/// A task for a client, due at [date] and [time].
class ActivityTask extends ClientActivity {
  const ActivityTask({
    required super.id,
    required super.projectId,
    required super.title,
    required super.description,
    required super.status,
    required super.date,
    required super.time,
    super.isFromClient,
    required this.priority,
  });

  ActivityTask.fromJson(Map<String, dynamic> json)
    : priority = ActivityPriority.values.byName(json['priority'] as String),
      super._fromJson(json, 'eta');

  final ActivityPriority priority;

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'eta_date': DateFormatters.isoDate(date),
    'eta_time': time,
    'priority': priority.name,
  };
}

/// A meeting from [date] and [time] to [endDate] and [endTime].
class ActivityMeeting extends ClientActivity {
  const ActivityMeeting({
    required super.id,
    required super.projectId,
    required super.title,
    required super.description,
    required super.status,
    required super.date,
    required super.time,
    super.isFromClient,
    required this.endDate,
    required this.endTime,
    required this.venue,
  });

  ActivityMeeting.fromJson(Map<String, dynamic> json)
    : endDate = DateTime.parse(json['to_date'] as String),
      endTime = json['to_time'] as String,
      venue = MeetingVenue.from(json['venue'] as String),
      super._fromJson(json, 'from');

  final DateTime endDate;
  final String endTime;
  final MeetingVenue venue;

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'from_date': DateFormatters.isoDate(date),
    'from_time': time,
    'to_date': DateFormatters.isoDate(endDate),
    'to_time': endTime,
    'venue': venue.value,
  };
}
