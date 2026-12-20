import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/project_colors.dart';
import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';

void main() {
  test('a project colour shows as stored, and charcoal follows the theme', () {
    const charcoal = ProjectColors.charcoal;
    expect(
      ProjectColors.of('#123456', AppColors.light),
      const Color(0xFF123456),
    );
    for (final palette in [AppColors.light, AppColors.dark]) {
      expect(ProjectColors.of(charcoal, palette), palette.primary);
      expect(ProjectColors.on(charcoal, palette), palette.primaryForeground);
      expect(ProjectColors.of('blue', palette), palette.primary);
    }
  });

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
