import 'package:flutter_test/flutter_test.dart';

import 'package:dayflow/features/client_activities/activity_meta.dart';
import 'package:dayflow/features/dashboard/dashboard_stats.dart';
import 'package:dayflow/models/client_activity.dart';

void main() {
  final date = DateTime(2026, 12, 10);
  final activities = <ClientActivity>[
    ActivityTask(
      id: 't',
      projectId: 'p',
      title: 'T',
      date: date,
      time: '9:00 AM',
    ),
    ActivityTask(
      id: 'u',
      projectId: 'p',
      title: 'U',
      date: date,
      time: '9:00 AM',
      status: ActivityStatus.completed,
    ),
    ActivityMeeting(
      id: 'm',
      projectId: 'p',
      title: 'M',
      date: date,
      time: '3:00 PM',
      endDate: date,
      endTime: '4:00 PM',
    ),
  ];

  test('meta lines describe each kind', () {
    expect(activityMeta(activities[0], 'Site'), [
      'Site',
      'Due Thu, Dec 10, 9:00 AM',
      'Medium priority',
    ]);
    expect(activityMeta(activities[2], 'Site').last, 'Online');
    // A page of one project doesn't repeat its name.
    expect(activityMeta(activities[2], null).first, startsWith('Thu'));
  });

  test('totals and the dashboard snapshot count open work', () {
    final totals = activityTotals(activities);
    expect(totals, (
      openTasks: 1,
      doneTasks: 1,
      openMeetings: 1,
      doneMeetings: 0,
    ));
    expect(activitySnapshot((tasks: 3, meetings: 1)), [
      ('Open client tasks', '3'),
      ('Open meetings', '1'),
    ]);
    expect(activitySnapshot(null).first.$2, '–');
  });

  test('withStatus keeps the kind and its fields', () {
    final done = activities[2].withStatus(ActivityStatus.completed);
    expect(done, isA<ActivityMeeting>());
    expect((done as ActivityMeeting).endTime, '4:00 PM');
  });
}
