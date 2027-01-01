import 'package:dayflow/models/activity_options.dart';
import 'package:dayflow/models/client_activity.dart';

/// Dummy client tasks and meetings, dated around today. A few are
/// raised by the client, in their portal on web.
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
        description: '',
        date: inDays(-3),
        time: '11:00 AM',
        status: ActivityStatus.completed,
        isFromClient: true,
        priority: ActivityPriority.medium,
      ),
      ActivityTask(
        id: 'a3',
        projectId: 'p3',
        title: 'Swap the booking widget',
        description: '',
        status: ActivityStatus.pending,
        date: inDays(7),
        time: '2:00 PM',
        priority: ActivityPriority.medium,
      ),
      ActivityTask(
        id: 'a4',
        projectId: 'p5',
        title: 'Upload new project photos',
        description: '',
        status: ActivityStatus.pending,
        date: inDays(2),
        time: '10:00 AM',
        isFromClient: true,
        priority: ActivityPriority.low,
      ),
      ActivityMeeting(
        id: 'a5',
        projectId: 'p2',
        title: 'Holiday menu review',
        description: '',
        status: ActivityStatus.pending,
        date: inDays(1),
        time: '3:00 PM',
        endDate: inDays(1),
        endTime: '4:00 PM',
        venue: MeetingVenue.online,
        meetLink: 'https://meet.google.com/abc-defg-hij',
      ),
      ActivityMeeting(
        id: 'a6',
        projectId: 'p3',
        title: 'Kick-off for the new site',
        description: '',
        date: inDays(-12),
        time: '10:00 AM',
        endDate: inDays(-12),
        endTime: '11:30 AM',
        status: ActivityStatus.completed,
        venue: MeetingVenue.inOffice,
      ),
    ];
  }
}
