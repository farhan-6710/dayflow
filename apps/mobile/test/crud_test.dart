import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Add, edit, delete, search and filter on the sample data.
void main() {
  setUpAll(loadFonts);

  Future<void> start(WidgetTester tester, String tab) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, tab);
  }

  Future<void> pickRepeat(WidgetTester tester, String choice) async {
    await tester.tap(find.text('Every day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(choice));
    await tester.pumpAndSettle();
  }

  testWidgets('editing a project renames it', (tester) async {
    await start(tester, 'Projects');
    await rowAction(tester, 'Testing site', 'Edit');
    await fillSheetAndSave(tester, ['Testing site v2']);
    expect(find.text('Project updated'), findsOneWidget);
    expect(find.text('Testing site v2').hitTestable(), findsOneWidget);
  });

  testWidgets('deleting a project removes it after confirming', (tester) async {
    await start(tester, 'Projects');
    await rowAction(tester, 'Testing site', 'Delete');
    expect(find.text('Project deleted'), findsOneWidget);
    expect(find.text('Testing site').hitTestable(), findsNothing);
    // The All tab.
    expect(find.text('All (14)').hitTestable(), findsOneWidget);
  });

  testWidgets('the Inactive filter shows only inactive projects', (
    tester,
  ) async {
    await start(tester, 'Projects');
    await tester.tap(find.text('Inactive (2)').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Mantoor intranet pilot').hitTestable(), findsOneWidget);
    expect(find.text('Testing site').hitTestable(), findsNothing);
  });

  testWidgets('a new task lands on the selected day', (tester) async {
    await start(tester, 'My Calendar');
    await tester.tap(find.bySemanticsLabel('Add task').hitTestable());
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['Call the printer']);
    expect(find.text('Task added'), findsOneWidget);
    // `.last`: it also shows on Home, behind this page
    await scrollTo(tester, find.text('Call the printer').last);
    expect(find.text('Call the printer').hitTestable(), findsOneWidget);
  });

  testWidgets('a reminder needs a repeat day', (tester) async {
    await start(tester, 'Reminders');
    await tester.tap(find.bySemanticsLabel('New reminder').hitTestable());
    await tester.pumpAndSettle();
    await pickRepeat(tester, 'Custom days');
    for (final day in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
      // `.last`: the calendar's weekday names have the same labels.
      await tester.tap(find.bySemanticsLabel(day).last);
      await tester.pump();
    }
    await fillSheetAndSave(tester, ['Water plants']);
    expect(find.text('Choose at least one day'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Mon').last);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Reminder added'), findsOneWidget);
    // `.last`: it also shows on Home, behind this page
    await scrollTo(tester, find.text('Water plants').last);
    expect(find.text('Water plants').hitTestable(), findsOneWidget);
  });

  testWidgets('a one-time reminder needs a date, and then shows it', (
    tester,
  ) async {
    await start(tester, 'Reminders');
    await tester.tap(find.bySemanticsLabel('New reminder').hitTestable());
    await tester.pumpAndSettle();
    await pickRepeat(tester, 'Only once, on a date');
    expect(find.text('On these days'), findsNothing);
    expect(find.text('Turn off for now'), findsNothing);
    await fillSheetAndSave(tester, ['Wish happy new year']);
    expect(find.text('Date is required'), findsOneWidget);

    await tester.tap(find.text('Choose a date'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Next month').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('15').hitTestable());
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Reminder added'), findsOneWidget);
    // The toast may cover the row, so only check that it is there
    expect(find.text('One time'), findsOneWidget);
    expect(find.text('Wish happy new year'), findsWidgets);
  });
}
