import 'package:dayflow/models/client_activity.dart';

/// Dummy client tasks, meetings and calls, dated around today. A few are
/// raised by the client, as the client portal would save them.
abstract final class DummyActivities {
  static List<ClientActivity> build(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    DateTime inDays(int days) => today.add(Duration(days: days));
    return [
      ActivityTask(
        id: 'a1',
        projectId: 'p2',
        title: 'Add the gift card page',
        description: 'Layout, copy and a buy button.',
        date: inDays(4),
        time: '5:00 PM',
        status: ActivityStatus.inProgress,
        priority: ActivityPriority.high,
      ),
      ActivityTask(
        id: 'a2',
        projectId: 'p2',
        title: 'Fix the menu PDF link',
        date: inDays(-3),
        time: '11:00 AM',
        status: ActivityStatus.completed,
        raisedBy: RaisedBy.client,
      ),
      ActivityTask(
        id: 'a3',
        projectId: 'p3',
        title: 'Swap the booking widget',
        date: inDays(7),
        time: '2:00 PM',
        priority: ActivityPriority.medium,
      ),
      ActivityTask(
        id: 'a4',
        projectId: 'p5',
        title: 'Upload new project photos',
        date: inDays(2),
        time: '10:00 AM',
        raisedBy: RaisedBy.client,
        priority: ActivityPriority.low,
      ),
      ActivityMeeting(
        id: 'a5',
        projectId: 'p2',
        title: 'Holiday menu review',
        date: inDays(1),
        time: '3:00 PM',
        endTime: '4:00 PM',
        venue: MeetingVenue.clientLocation,
      ),
      ActivityMeeting(
        id: 'a6',
        projectId: 'p3',
        title: 'Kick-off for the new site',
        date: inDays(-12),
        time: '10:00 AM',
        endTime: '11:30 AM',
        status: ActivityStatus.completed,
        venue: MeetingVenue.inOffice,
      ),
      ActivityCall(
        id: 'a7',
        projectId: 'p2',
        title: 'Check-in call with Mukta',
        date: inDays(-1),
        time: '12:30 PM',
        status: ActivityStatus.completed,
        durationMinutes: 20,
      ),
      ActivityCall(
        id: 'a8',
        projectId: 'p4',
        title: 'Hosting renewal call',
        date: inDays(5),
        time: '4:00 PM',
        durationMinutes: 15,
        raisedBy: RaisedBy.client,
      ),
      ActivityCall(
        id: 'a9',
        projectId: 'p6',
        title: 'Quote follow-up',
        date: inDays(3),
        time: '9:30 AM',
        status: ActivityStatus.inProgress,
      ),
    ];
  }
}
