import 'package:dayflow/features/my_calendar/calendar_day_cell.dart';
import 'package:dayflow/features/my_calendar/calendar_month.dart';
import 'package:dayflow/features/my_calendar/month_banner.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// My Calendar loads only the month that shows, and never calls a day empty
/// before it has loaded.
void main() {
  setUpAll(loadFonts);

  final now = DateTime.now();
  final nextMonth = DateTime(now.year, now.month + 1);
  final monthAfter = DateTime(now.year, now.month + 2);
  final firstDay = find.byWidgetPredicate(
    (cell) => cell is CalendarDayCell && cell.inMonth && cell.day == 1,
  );

  // The other month has one task, on its first day
  Future<FakeServer> openCalendar(WidgetTester tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer()
      ..clear()
      ..addTask({
        'title': 'Yearly report',
        'status': 'todo',
        'priority': 'medium',
        'due_date': DateFormatters.isoDate(nextMonth),
        'due_time': '9:00 AM',
      });
    await enterApp(tester, server: server);
    await openTab(tester, 'My Calendar');
    return server;
  }

  Finder banner(String text) =>
      find.descendant(of: find.byType(MonthBanner), matching: find.text(text));

  testWidgets('only the weeks of the month that shows are asked for', (
    tester,
  ) async {
    final server = await openCalendar(tester);
    server.addresses.clear();
    await tester.tap(find.byTooltip('Next month').hitTestable());
    await tester.pumpAndSettle();
    final weeks = weeksOf(nextMonth);
    final from = DateFormatters.isoDate(weeks.first.first);
    final to = DateFormatters.isoDate(weeks.last.last);
    expect(server.addresses, contains('GET /tasks?from=$from&to=$to'));
    expect(server.addresses, contains('GET /activities?from=$from&to=$to'));
    expect(server.addresses, isNot(contains('GET /tasks?')));
    expect(banner('0 of 1 tasks done'), findsOneWidget);
  });

  testWidgets('a day of a month that is still loading is not called empty', (
    tester,
  ) async {
    final server = await openCalendar(tester);
    server.delay = const Duration(seconds: 1);
    await tester.tap(find.byTooltip('Next month').hitTestable());
    await tester.pump();
    await tester.tap(firstDay);
    await tester.pump();
    expect(find.text('This day has not loaded yet.'), findsOneWidget);
    expect(find.text('Nothing is planned for this day.'), findsNothing);
    expect(banner('Nothing planned this month'), findsNothing);

    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Yearly report').hitTestable(), findsOneWidget);
  });

  testWidgets('after two quick steps the last month shows, not a late answer', (
    tester,
  ) async {
    final server = await openCalendar(tester);
    // The first step is the slow one
    server.delay = const Duration(seconds: 3);
    await tester.tap(find.byTooltip('Next month').hitTestable());
    await tester.pump();
    server.delay = const Duration(milliseconds: 100);
    await tester.tap(find.byTooltip('Next month').hitTestable());
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(banner(DateFormatters.monthYear(monthAfter)), findsOneWidget);
    expect(banner('Nothing planned this month'), findsOneWidget);
  });
}
