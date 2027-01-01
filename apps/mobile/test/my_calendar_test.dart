import 'package:dayflow/features/my_calendar/calendar_day_cell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// My Calendar shows tasks with client tasks and meetings, and filters by
/// client. A task can be on a project.
void main() {
  setUpAll(loadFonts);

  Future<void> showMonth(WidgetTester tester, String button) async {
    await tester.tap(find.byTooltip(button).hitTestable());
    await tester.pumpAndSettle();
  }

  // Not the dimmed day with the same number, of the month before or after
  Finder dayCell(int day) => find.byWidgetPredicate(
    (cell) => cell is CalendarDayCell && cell.inMonth && cell.day == day,
  );

  testWidgets('a client meeting shows beside the day\'s tasks', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'My Calendar');
    // Tomorrow has a task and the online meeting
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    // On the last day of a month, tomorrow is on the next page
    if (tomorrow.month != now.month) await showMonth(tester, 'Next month');
    await tester.tap(dayCell(tomorrow.day));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Holiday menu review'));
    expect(find.text('Review Saptagiri homepage').hitTestable(), findsOne);
    expect(find.text('Holiday menu review').hitTestable(), findsOne);
  });

  testWidgets('the filter shows only one client\'s work', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'My Calendar');
    expect(find.text('Plan tomorrow').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Filter by client'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eat Rite').last);
    await tester.pumpAndSettle();
    expect(find.text('Reply to client emails').hitTestable(), findsOneWidget);
    expect(find.text('Plan tomorrow').hitTestable(), findsNothing);
  });

  testWidgets('a new task is saved on its project', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await openTab(tester, 'My Calendar');
    await tester.tap(find.bySemanticsLabel('Add task').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Personal (no project)').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saptagiri hotel site · Hotel Saptagiri').last);
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['Send report']);
    expect(
      server.requests.where((name) => name.startsWith('POST /tasks')).single,
      contains('"project_id":"p3"'),
    );
  });
}
