import 'package:dayflow/models/has_id.dart';

// The kinds live in a part file: a sealed class's subtypes must share
// its library, and the part keeps each file short.
part 'activity_kinds.dart';

/// Where an activity stands, with the web's labels.
enum ActivityStatus {
  pending('Pending', 'pending'),
  inProgress('In progress', 'in_progress'),
  completed('Completed', 'completed');

  const ActivityStatus(this.label, this.dbValue);

  final String label;

  /// The value the API uses.
  final String dbValue;

  bool get isOpen => this != completed;
}

/// The two kinds of activity with a list, as tabs: plural and singular labels.
enum ActivityKind {
  task('Tasks', 'Task'),
  meeting('Meetings', 'Meeting');

  const ActivityKind(this.label, this.singular);

  final String label;
  final String singular;
}

/// A project an activity can go on.
typedef ActivityProject = ({String id, String name});

/// Who raised an activity, like `raised_by`.
enum RaisedBy { workspace, client }

enum ActivityPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const ActivityPriority(this.label);

  final String label;
}

enum MeetingVenue {
  clientLocation('Client location', 'client_location'),
  inOffice('In office', 'in_office'),
  online('Online', 'online');

  const MeetingVenue(this.label, this.dbValue);

  final String label;

  /// The value the API uses.
  final String dbValue;
}

/// A client activity on a project: a task or a meeting. Times are display
/// text, as stored.
sealed class ClientActivity implements HasId {
  const ClientActivity({
    required this.id,
    required this.projectId,
    required this.title,
    required this.date,
    required this.time,
    this.description = '',
    this.status = ActivityStatus.pending,
    this.raisedBy = RaisedBy.workspace,
  });

  @override
  final String id;
  final String projectId;
  final String title;
  final String description;
  final ActivityStatus status;
  final RaisedBy raisedBy;

  /// When it is due (task) or starts (meeting).
  final DateTime date;
  final String time;

  ActivityKind get kind => switch (this) {
    ActivityTask() => ActivityKind.task,
    ActivityMeeting() => ActivityKind.meeting,
  };

  /// The same activity in another status.
  ClientActivity withStatus(ActivityStatus status);
}
