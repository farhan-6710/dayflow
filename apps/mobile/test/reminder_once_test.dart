import 'package:flutter_test/flutter_test.dart';

import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/models/reminder.dart';

/// A reminder that rings once, on a date.
void main() {
  // Wednesday 9 December 2026, 10:00.
  final now = DateTime(2026, 12, 9, 10);

  Reminder reminder({String time = '9:00 AM', DateTime? on}) => Reminder(
    id: 'r',
    title: 'R',
    description: '',
    time: time,
    days: on == null ? List.filled(7, true) : List.filled(7, false),
    remindOn: on,
  );

  final newYear = reminder(time: '11:50 PM', on: DateTime(2026, 12, 30));

  test('rings once, on its date', () {
    expect(newYear.firstAlerts(now), [DateTime(2026, 12, 30, 23, 50)]);
    expect(nextReminderLabel(newYear, now), 'Next: Wed, Dec 30, 11:50 PM');
  });

  test('is over after its time', () {
    final after = DateTime(2026, 12, 30, 23, 50);
    expect(newYear.firstAlerts(after), isEmpty);
    expect(newYear.isActiveOn(after), isFalse);
    expect(nextReminderLabel(newYear, after), 'Passed: Dec 30, 2026, 11:50 PM');
  });

  test('says the year when it is another one', () {
    final later = reminder(on: DateTime(2027, 3, 5));
    expect(nextReminderLabel(later, now), 'Next: Mar 5, 2027, 9:00 AM');
  });

  test('the list starts with what rings next and ends with what is over', () {
    final over = reminder(on: DateTime(2026, 12));
    final daily = reminder();
    expect(sortedByNext([over, newYear, daily], now), [daily, newYear, over]);
  });

  test('a new date is a new alert, and is stored as a date', () {
    final moved = reminder(time: '11:50 PM', on: DateTime(2026, 12, 31));
    expect(moved.alertPlan, isNot(newYear.alertPlan));
    expect(moved.toJson()['remind_on'], '2026-12-31');
    final back = Reminder.fromJson({'id': 'r', ...moved.toJson()});
    expect(back.remindOn, DateTime(2026, 12, 31));
  });
}
