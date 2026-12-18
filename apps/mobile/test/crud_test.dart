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

  testWidgets('a new client needs its fields, then joins the list', (
    tester,
  ) async {
    await start(tester, 'Clients');
    await tester.tap(find.bySemanticsLabel('New client').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Company is required'), findsOneWidget);
    expect(find.text('Fix the highlighted fields first'), findsOneWidget);

    await fillSheetAndSave(tester, ['Zen Studio', 'Ana', 'ana@zen.studio']);
    expect(find.text('Client added'), findsOneWidget);
    // The Total card and the All Clients pill both count the new client.
    expect(find.text('12').hitTestable(), findsNWidgets(2));
    await scrollTo(tester, find.text('Zen Studio'));
    expect(find.text('Zen Studio').hitTestable(), findsOneWidget);
  });

  testWidgets('client search narrows the list and shows the empty state', (
    tester,
  ) async {
    await start(tester, 'Clients');
    final search = find.widgetWithText(
      TextField,
      'Search clients, company or email...',
    );
    await tester.enterText(search, 'saptagiri');
    await tester.pumpAndSettle();
    expect(find.text('Hotel Saptagiri').hitTestable(), findsOneWidget);
    expect(find.text('Almo Laminates').hitTestable(), findsNothing);

    await tester.enterText(search, 'no such client');
    await tester.pumpAndSettle();
    expect(find.text('No clients').hitTestable(), findsOneWidget);
  });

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
    // The Total card and the All Projects pill.
    expect(find.text('14').hitTestable(), findsNWidgets(2));
  });

  testWidgets('the Inactive filter shows only inactive projects', (
    tester,
  ) async {
    await start(tester, 'Projects');
    await tester.tap(find.text('Inactive').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Mantoor intranet pilot').hitTestable(), findsOneWidget);
    expect(find.text('Testing site').hitTestable(), findsNothing);
  });

  testWidgets('a new task lands on the selected day', (tester) async {
    await start(tester, 'Tasks');
    await tester.tap(find.bySemanticsLabel('Add task').hitTestable());
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['Call the printer']);
    expect(find.text('Task added'), findsOneWidget);
    await scrollTo(tester, find.text('Call the printer'));
    expect(find.text('Call the printer').hitTestable(), findsOneWidget);
  });

  testWidgets('a reminder needs a repeat day', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await tester.tap(find.byTooltip('Open menu').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily Reminders').last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('New reminder').hitTestable());
    await tester.pumpAndSettle();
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
    await scrollTo(tester, find.text('Water plants'));
    expect(find.text('Water plants').hitTestable(), findsOneWidget);
  });
}
