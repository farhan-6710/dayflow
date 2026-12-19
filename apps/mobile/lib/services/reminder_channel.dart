import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Android fixes a channel's sound when it is first made, so the custom sound
/// needed a new channel. The old one, with the default sound, is deleted.
const oldReminderChannel = 'reminders';

/// How a reminder alert shows, with the DayFlow chime `notification_sound.wav`:
/// Android `res/raw`, iOS `Runner`.
const reminderChannel = NotificationDetails(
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
