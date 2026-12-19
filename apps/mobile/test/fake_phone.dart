import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/reminder_alerts.dart';

/// A live chat without a network: nothing ever arrives.
void Function() fakeChat({
  required void Function() onConnect,
  required void Function(ActivityMessage message) onMessage,
  required void Function(String id) onDeleted,
}) => () {};

/// The phone's alerts, without a phone.
class FakeReminderAlerts implements ReminderAlerts {
  int scheduled = 0;

  @override
  Future<void> scheduleAll(List<Reminder> reminders) async =>
      scheduled = reminders.length;

  @override
  Future<void> cancelAll() async => scheduled = 0;

  @override
  Future<bool> canAlertOnTime() async => true;

  @override
  Future<void> askToAlertOnTime() async {}

  @override
  Future<bool> canNotify() async => true;
}
