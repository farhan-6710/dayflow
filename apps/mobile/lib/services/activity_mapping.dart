import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// Converts client tasks and meetings to models and back, as web stores them.
abstract final class ActivityMapping {
  /// The API answers `{ tasks, meetings }`.
  static List<ClientActivity> fromAnswer(Json answer) => [
    for (final row in answer['tasks'] as List<dynamic>)
      taskFromRow(row as Json),
    for (final row in answer['meetings'] as List<dynamic>)
      meetingFromRow(row as Json),
  ];

  static ActivityTask taskFromRow(Json row) => ActivityTask(
    id: row['id'] as String,
    projectId: row['project_id'] as String,
    title: row['title'] as String,
    description: row['description'] as String? ?? '',
    status: _status(row),
    raisedBy: _raisedBy(row),
    date: DateTime.parse(row['eta_date'] as String),
    time: row['eta_time'] as String,
    priority: ActivityPriority.values.byName(row['priority'] as String),
  );

  static ActivityMeeting meetingFromRow(Json row) => ActivityMeeting(
    id: row['id'] as String,
    projectId: row['project_id'] as String,
    title: row['title'] as String,
    description: row['description'] as String? ?? '',
    status: _status(row),
    raisedBy: _raisedBy(row),
    date: DateTime.parse(row['from_date'] as String),
    time: row['from_time'] as String,
    endDate: DateTime.parse(row['to_date'] as String),
    endTime: row['to_time'] as String,
    venue: MeetingVenue.values.firstWhere((v) => v.dbValue == row['venue']),
  );

  static Json toRow(ClientActivity activity) => {
    'project_id': activity.projectId,
    'raised_by': activity.raisedBy.name,
    'title': activity.title,
    'description': activity.description.isEmpty ? null : activity.description,
    'status': activity.status.dbValue,
    ...switch (activity) {
      ActivityTask() => {
        'eta_date': DateFormatters.isoDate(activity.date),
        'eta_time': activity.time,
        'priority': activity.priority.name,
      },
      ActivityMeeting() => {
        'from_date': DateFormatters.isoDate(activity.date),
        'from_time': activity.time,
        'to_date': DateFormatters.isoDate(activity.endDate),
        'to_time': activity.endTime,
        'venue': activity.venue.dbValue,
      },
    },
  };

  static ActivityStatus _status(Json row) =>
      ActivityStatus.values.firstWhere((s) => s.dbValue == row['status']);

  static RaisedBy _raisedBy(Json row) =>
      RaisedBy.values.byName(row['raised_by'] as String);
}
