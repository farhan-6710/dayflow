import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/local_zone.dart';
import 'package:dayflow/services/reminder_channel.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Hands reminder alerts to the phone's operating system, which fires them
/// on time even when the app is closed. See docs/mobile/ARCHITECTURE.md.
class ReminderAlerts {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// What the alerts now scheduled were built from. A sync that changes
  /// nothing leaves them alone: rebuilding after an alert's minute (while it
  /// waits to be shown) would move it to its next day and skip this one.
  String? _scheduledFor;

  /// The change running now. The next one waits for it: the app loads the
  /// reminders twice when it opens, and two at once could leave double alerts.
  Future<void> _running = Future.value();

  Future<void> _afterRunning(Future<void> Function() change) =>
      _running = _running.catchError((_) {}).then((_) => change());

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
    await _android?.deleteNotificationChannel(channelId: oldReminderChannel);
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
  Future<void> scheduleAll(List<Reminder> reminders) =>
      _afterRunning(() => _schedule(reminders));

  Future<void> _schedule(List<Reminder> reminders) async {
    await _start();
    await _android?.requestNotificationsPermission();
    final zone = await LocalZone.apply();
    // An alarm clock alert is never held back by Doze or battery savers
    final mode = await canAlertOnTime()
        ? AndroidScheduleMode.alarmClock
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
      for (final first in reminder.firstAlerts(DateTime.now())) {
        await _plugin.zonedSchedule(
          id: id++,
          scheduledDate: tz.TZDateTime.from(first, tz.local),
          notificationDetails: reminderChannel,
          androidScheduleMode: mode,
          title: reminder.title,
          body: reminder.description.isEmpty
              ? 'Reminder at ${reminder.time}'
              : reminder.description,
          matchDateTimeComponents: _repeatOf(reminder),
        );
      }
    }
    _scheduledFor = plan;
  }

  /// One with a date rings once, so it has no repeat.
  DateTimeComponents? _repeatOf(Reminder reminder) {
    if (reminder.remindOn != null) return null;
    final isEveryDay = !reminder.days.contains(false);
    return isEveryDay
        ? DateTimeComponents.time
        : DateTimeComponents.dayOfWeekAndTime;
  }

  /// Cancels every scheduled alert, on sign-out.
  Future<void> cancelAll() => _afterRunning(() async {
    await _start();
    await _plugin.cancelAllPendingNotifications();
    _scheduledFor = null;
  });
}
