import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// Converts between a `reminders` row and a [Reminder], as web stores it:
/// `days_of_week` is `{mon,wed}`, `disabled_until` is a `yyyy-mm-dd` date.
abstract final class ReminderMapping {
  static const _dayKeys = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

  static Reminder fromRow(Map<String, dynamic> row) {
    final keys = (row['days_of_week'] as List<dynamic>? ?? const []).toSet();
    final until = row['disabled_until'] as String?;
    return Reminder(
      id: row['id'] as String,
      title: row['title'] as String,
      description: row['description'] as String? ?? '',
      time: row['reminder_time'] as String,
      days: [for (final key in _dayKeys) keys.contains(key)],
      isDisabled: row['is_disabled'] as bool? ?? false,
      disabledUntil: until == null ? null : DateTime.parse(until),
    );
  }

  /// The columns a save writes. `user_id` is added on insert.
  static Map<String, Object?> toRow(Reminder reminder) {
    final until = reminder.isDisabled ? reminder.disabledUntil : null;
    return {
      'title': reminder.title,
      'description': reminder.description.isEmpty ? null : reminder.description,
      'reminder_time': reminder.time,
      'days_of_week': [
        for (final (index, on) in reminder.days.indexed)
          if (on) _dayKeys[index],
      ],
      'is_disabled': reminder.isDisabled,
      'disabled_until': until == null ? null : DateFormatters.isoDate(until),
    };
  }
}
