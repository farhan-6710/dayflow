import 'package:dayflow/models/has_id.dart';

// The three kinds live in a part file: a sealed class's subtypes must share
// its library, and the part keeps each file short.
part 'activity_kinds.dart';

/// Where an activity stands, with the web's labels.
enum ActivityStatus {
  pending('Pending'),
  inProgress('In progress'),
  completed('Completed');

  const ActivityStatus(this.label);

  final String label;

  bool get isOpen => this != completed;
}

/// The three activity types, as tabs: plural and singular labels.
enum ActivityKind {
  task('Tasks', 'Task'),
  meeting('Meetings', 'Meeting'),
  call('Calls', 'Call');

  const ActivityKind(this.label, this.singular);

  final String label;
  final String singular;
}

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
  clientLocation('Client location'),
  inOffice('In office'),
  online('Online');

  const MeetingVenue(this.label);

  final String label;
}

/// A client activity on a project: a task, a meeting or a call (the three
/// `client_activity_*` tables). Times are display text, as stored.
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

  /// When it is due (task) or starts (meeting, call).
  final DateTime date;
  final String time;

  ActivityKind get kind => switch (this) {
    ActivityTask() => ActivityKind.task,
    ActivityMeeting() => ActivityKind.meeting,
    ActivityCall() => ActivityKind.call,
  };

  /// The same activity in another status.
  ClientActivity withStatus(ActivityStatus status);
}
