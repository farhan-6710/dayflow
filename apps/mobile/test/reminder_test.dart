import 'package:dayflow/features/reminders/reminder_schedule.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which alerts the phone schedules, and the row web reads back.
void main() {
  // Wednesday 9 December 2026, 10:00.
  final now = DateTime(2026, 12, 9, 10);
  const everyDay = [true, true, true, true, true, true, true];
  const monAndFri = [true, false, false, false, true, false, false];

  Reminder reminder({
    String time = '9:00 AM',
    List<bool> days = everyDay,
    bool isDisabled = false,
    DateTime? until,
  }) => Reminder(
    id: 'r',
    title: 'R',
    description: '',
    time: time,
    days: days,
    isDisabled: isDisabled,
    disabledUntil: until,
  );

  group('firstAlerts', () {
    test('every day is one alert, tomorrow once today has passed', () {
      expect(reminder().firstAlerts(now), [DateTime(2026, 12, 10, 9)]);
    });

    test('chosen days get one weekly alert each', () {
      expect(reminder(time: '6:30 PM', days: monAndFri).firstAlerts(now), [
        DateTime(2026, 12, 11, 18, 30),
        DateTime(2026, 12, 14, 18, 30),
      ]);
    });

    test('off for good schedules nothing', () {
      expect(reminder(isDisabled: true).firstAlerts(now), isEmpty);
    });

    test('off until a date starts the day after it', () {
      final until = DateTime(2026, 12, 20);
      expect(reminder(isDisabled: true, until: until).firstAlerts(now), [
        DateTime(2026, 12, 21, 9),
      ]);
    });

    test('an unreadable time schedules nothing', () {
      expect(reminder(time: 'soon').firstAlerts(now), isEmpty);
    });
  });

  test('the alert plan changes only when the alerts would', () {
    expect(reminder().alertPlan, reminder().alertPlan);
    expect(reminder().alertPlan, isNot(reminder(time: '9:01 AM').alertPlan));
    expect(reminder().alertPlan, isNot(reminder(days: monAndFri).alertPlan));
    expect(
      reminder().alertPlan,
      isNot(reminder(isDisabled: true, until: now).alertPlan),
    );
  });

  group('nextReminderLabel', () {
    test('is today when the time is still to come', () {
      expect(
        nextReminderLabel(reminder(time: '6:00 PM'), now),
        'Next: Today, 6:00 PM',
      );
    });

    test('is tomorrow when today has passed', () {
      expect(
        nextReminderLabel(reminder(time: '7:00 AM'), now),
        'Next: Tomorrow, 7:00 AM',
      );
    });

    test('names the weekday further ahead', () {
      const mondays = [true, false, false, false, false, false, false];
      expect(
        nextReminderLabel(reminder(time: '7:00 AM', days: mondays), now),
        'Next: Monday, 7:00 AM',
      );
    });

    test('says when a reminder is off', () {
      final until = DateTime(2026, 12, 20);
      expect(
        nextReminderLabel(reminder(isDisabled: true, until: until), now),
        'Off until Dec 20, 9:00 AM',
      );
    });
  });

  test('a row round-trips in the shape web stores', () {
    final row = {
      'id': 'a1',
      'title': 'Stand-up',
      'description': null,
      'reminder_time': '9:30 AM',
      'days_of_week': ['mon', 'fri'],
      'remind_on': null,
      'is_disabled': true,
      'disabled_until': '2026-12-20',
    };
    final parsed = Reminder.fromJson(row);
    expect(parsed.days, monAndFri);
    expect(parsed.description, '');
    expect(parsed.toJson(), {
      'title': 'Stand-up',
      'description': null,
      'reminder_time': '9:30 AM',
      'days_of_week': ['mon', 'fri'],
      'remind_on': null,
      'is_disabled': true,
      'disabled_until': '2026-12-20',
    });
  });
}
