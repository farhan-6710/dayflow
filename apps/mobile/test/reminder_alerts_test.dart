import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayflow/services/reminder_alerts.dart';

import 'dummy_data/dummy_reminders.dart';

/// What the app asks the phone to schedule.
void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const alerts = MethodChannel('dexterous.com/flutter/local_notifications');
  const zone = MethodChannel('flutter_timezone');
  final calls = <String>[];

  setUpAll(AndroidFlutterLocalNotificationsPlugin.registerWith);

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(alerts, (call) async {
      calls.add(call.method);
      return true;
    });
    messenger.setMockMethodCallHandler(
      zone,
      (_) async => {'identifier': 'Asia/Calcutta'},
    );
  });

  int count(String method) => calls.where((call) => call == method).length;

  test('two loads at the same time schedule each alert once', () async {
    final reminders = DummyReminders.all;
    final phone = ReminderAlerts();
    await Future.wait([
      phone.scheduleAll(reminders),
      phone.scheduleAll(reminders),
    ]);
    final wanted = reminders.expand((r) => r.firstAlerts(DateTime.now()));
    expect(count('zonedSchedule'), wanted.length);
    expect(count('cancelAllPendingNotifications'), 1);
  });

  test('signing out while alerts are being scheduled leaves none', () async {
    final phone = ReminderAlerts();
    await Future.wait([
      phone.scheduleAll(DummyReminders.all),
      phone.cancelAll(),
    ]);
    expect(calls.last, 'cancelAllPendingNotifications');
  });
}
