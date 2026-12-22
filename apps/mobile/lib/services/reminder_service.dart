import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/api_client.dart';

/// Get all reminders.
Future<List<Reminder>> getReminders() async {
  final rows = await api.getList('/reminders');
  return rows.map(Reminder.fromJson).toList();
}

/// Add a reminder.
Future<void> createReminder(Reminder reminder) =>
    api.post('/reminders', reminder.toJson());

/// Change a reminder.
Future<void> updateReminder(Reminder reminder) =>
    api.put('/reminders/${reminder.id}', reminder.toJson());

/// Delete a reminder.
Future<void> deleteReminder(String id) => api.delete('/reminders/$id');
