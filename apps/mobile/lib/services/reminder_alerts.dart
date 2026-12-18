import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/local_zone.dart';

/// Hands reminder alerts to the phone's operating system, which fires them
/// on time even when the app is closed. See docs/mobile/REMINDERS.md.
class ReminderAlerts {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// What the alerts now scheduled were built from. A sync that changes
  /// nothing leaves them alone: rebuilding after an alert's minute (while it
  /// waits to be shown) would move it to its next day and skip this one.
  String? _scheduledFor;

  /// Android fixes a channel's sound when it is first made, so the custom
  /// sound needs a new channel; the old default-sound one is deleted.
  static const _oldChannelId = 'reminders';

  /// The DayFlow chime, `notification_sound.wav`: Android `res/raw`, iOS `Runner`.
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders_sound',
      'Reminders',
      channelDescription: 'Alerts for your daily reminders',
      importance: Importance.high,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound('notification_sound'),
    ),
    iOS: DarwinNotificationDetails(sound: 'notification_sound.wav'),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Starts the plugin once per run.
  Future<void> _start() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        // White mark from `bun run icons:generate`; kept from release shrinking
        // by res/raw/keep.xml.
        android: AndroidInitializationSettings('ic_stat_dayflow'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await _android?.deleteNotificationChannel(channelId: _oldChannelId);
    _ready = true;
  }

  /// Whether alerts can fire at the exact minute (Android 12+ asks the user).
  Future<bool> canAlertOnTime() async {
    await _start();
    return await _android?.canScheduleExactNotifications() ?? true;
  }

  /// Whether notifications are on for the app (Android 13+ asks; a user can
  /// also turn them off in Settings).
  Future<bool> canNotify() async {
    await _start();
    return await _android?.areNotificationsEnabled() ?? true;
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
    final zone = await LocalZone.apply();
    final mode = await canAlertOnTime()
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final plan = [
      zone,
      mode.name,
      ...reminders.map((r) => r.alertPlan),
    ].join('\n');
    if (plan == _scheduledFor) return;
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
    _scheduledFor = plan;
  }

  /// Cancels every scheduled alert, on sign-out.
  Future<void> cancelAll() async {
    await _start();
    await _plugin.cancelAllPendingNotifications();
    _scheduledFor = null;
  }
}
