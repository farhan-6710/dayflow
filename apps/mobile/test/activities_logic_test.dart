import 'package:flutter_test/flutter_test.dart';

import 'package:dayflow/data/app_data.dart';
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
      endTime: '4:00 PM',
    ),
    ActivityCall(
      id: 'c',
      projectId: 'p',
      title: 'C',
      date: date,
      time: '9:30 AM',
      durationMinutes: 15,
      status: ActivityStatus.completed,
    ),
  ];

  test('meta lines describe each kind', () {
    expect(activityMeta(activities[0], 'Site'), [
      'Site',
      'Due Thu, Dec 10, 9:00 AM',
      'Medium priority',
    ]);
    expect(activityMeta(activities[2], 'Site').last, 'Online');
    expect(activityMeta(activities[3], 'Site').last, '15 min');
  });

  test('totals and the dashboard snapshot count open work', () {
    final totals = activityTotals(activities);
    expect(totals, (openTasks: 1, doneTasks: 1, meetings: 1, calls: 1));
    expect(activitySnapshot(activities), [
      ('Open client tasks', '1'),
      ('Open meetings', '1'),
      ('Open calls', '0'),
    ]);
  });

  test('withStatus keeps the kind and its fields', () {
    final done = activities[2].withStatus(ActivityStatus.completed);
    expect(done, isA<ActivityMeeting>());
    expect((done as ActivityMeeting).endTime, '4:00 PM');
  });

  test('deleting a project or client removes what belongs to it', () {
    final data = AppData(now: DateTime(2026, 12, 9));
    data.deleteProject('p2');
    expect(data.notes.value.any((note) => note.projectId == 'p2'), isFalse);
    expect(data.activities.value.any((a) => a.projectId == 'p2'), isFalse);
    expect(data.links.value.any((link) => link.projectId == 'p2'), isFalse);

    data.deleteClient('c3');
    expect(data.messages.value.any((m) => m.clientId == 'c3'), isFalse);
    expect(data.projects.byId('p3')!.clientId, isNull);
    data.dispose();
  });
}
