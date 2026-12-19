/// Date text without a package: the app only needs a few fixed formats.
abstract final class DateFormatters {
  static const weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  static const weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static String _shortMonth(DateTime date) =>
      _months[date.month - 1].substring(0, 3);

  /// November 2026
  static String monthYear(DateTime date) =>
      '${_months[date.month - 1]} ${date.year}';

  /// Nov 5
  static String monthDay(DateTime date) => '${_shortMonth(date)} ${date.day}';

  /// Nov 5, 2026
  static String mediumDate(DateTime date) => '${monthDay(date)}, ${date.year}';

  /// Thu, Nov 5
  static String weekdayMonthDay(DateTime date) =>
      '${weekdays[date.weekday % 7]}, ${monthDay(date)}';

  /// Thursday, November 5
  static String longDay(DateTime date) =>
      '${weekdayNames[date.weekday - 1]}, ${_months[date.month - 1]} ${date.day}';

  /// Thu, 5 Nov 2026
  static String fullDay(DateTime date) =>
      '${weekdays[date.weekday % 7]}, ${date.day} ${_shortMonth(date)} ${date.year}';

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// The date at midnight, so days compare by value.
  static DateTime dayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// "2026-12-09": a `date` column's value.
  static String isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
