import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/project_colors.dart';
import 'package:dayflow/models/status_filter.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

void main() {
  test('StatusFilter.matches keeps only the chosen status', () {
    expect(StatusFilter.all.matches(isActive: false), isTrue);
    expect(StatusFilter.active.matches(isActive: false), isFalse);
    expect(StatusFilter.inactive.matches(isActive: false), isTrue);
    expect(StatusFilter.inactive.matches(isActive: true), isFalse);
  });

  test(
    'a project colour is a preset shade, the colour itself or a default',
    () {
      expect(ProjectColors.of('#3B82F6'), const Color(0xFF5577A3));
      expect(ProjectColors.of('#123456'), const Color(0xFF123456));
      expect(ProjectColors.of('blue'), ProjectColors.of('#ff7e21'));
    },
  );

  group('TimeText', () {
    test('reads and writes display times', () {
      expect(TimeText.parse('7:05 PM'), const TimeOfDay(hour: 19, minute: 5));
      expect(TimeText.parse('12:00 AM'), const TimeOfDay(hour: 0, minute: 0));
      expect(TimeText.parse('13:00 PM'), isNull);
      expect(TimeText.format(const TimeOfDay(hour: 0, minute: 30)), '12:30 AM');
      expect(TimeText.minutesOf('1:00 PM'), 780);
    });
  });

  group('DateFormatters', () {
    final date = DateTime(2026, 11, 5);

    test('formats the app date styles', () {
      expect(DateFormatters.monthYear(date), 'November 2026');
      expect(DateFormatters.weekdayMonthDay(date), 'Thu, Nov 5');
      expect(DateFormatters.fullDay(date), 'Thu, 5 Nov 2026');
    });

    test('sameDay ignores the time of day', () {
      expect(DateFormatters.sameDay(DateTime(2026, 11, 5, 9), date), isTrue);
      expect(DateFormatters.sameDay(DateTime(2026, 11, 6), date), isFalse);
    });
  });
}
