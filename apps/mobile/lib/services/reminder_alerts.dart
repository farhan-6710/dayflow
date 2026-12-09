import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:dayflow/models/reminder.dart';

/// Hands reminder alerts to the phone's operating system, which fires them
/// on time even when the app is closed. See docs/mobile/REMINDERS.md.
class ReminderAlerts {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Alerts for your daily reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Starts the plugin once per run.
  Future<void> _start() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    _ready = true;
  }

  /// Whether alerts can fire at the exact minute (Android 12+ asks the user).
  Future<bool> canAlertOnTime() async {
    await _start();
    return await _android?.canScheduleExactNotifications() ?? true;
  }

  /// Opens the system screen that allows exact alerts.
  Future<void> askToAlertOnTime() async {
    await _start();
    await _android?.requestExactAlarmsPermission();
  }

  /// Replaces every scheduled alert with the ones [reminders] need now.
  /// Alerts already showing stay in the tray.
  /// Asks for notification permission first; the phone remembers a "no".
  Future<void> scheduleAll(List<Reminder> reminders) async {
    await _start();
    await _android?.requestNotificationsPermission();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    final mode = await canAlertOnTime()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    await _plugin.cancelAllPendingNotifications();
    var id = 0;
    for (final reminder in reminders) {
      final repeat = reminder.days.contains(false)
          ? DateTimeComponents.dayOfWeekAndTime
          : DateTimeComponents.time;
      for (final first in reminder.firstAlerts(DateTime.now())) {
        await _plugin.zonedSchedule(
          id: id++,
          scheduledDate: tz.TZDateTime.from(first, tz.local),
          notificationDetails: _details,
          androidScheduleMode: mode,
          title: reminder.title,
          body: reminder.description.isEmpty
              ? 'Reminder at ${reminder.time}'
              : reminder.description,
          matchDateTimeComponents: repeat,
        );
      }
    }
  }

  /// Cancels every scheduled alert, on sign-out.
  Future<void> cancelAll() async {
    await _start();
    await _plugin.cancelAllPendingNotifications();
  }
}
