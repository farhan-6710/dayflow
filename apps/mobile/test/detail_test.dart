import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Project and client pages, opened from their lists.
void main() {
  setUpAll(loadFonts);

  Future<void> openRow(WidgetTester tester, String tab, String row) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, tab);
    await tester.tap(find.text(row).hitTestable());
    await tester.pumpAndSettle();
  }

  testWidgets('a project page shows details and can go inactive', (
    tester,
  ) async {
    await openRow(tester, 'Projects', 'Eat Rite site upkeep');
    expect(find.text('Project Details'), findsOneWidget);
    expect(find.textContaining('For Eat Rite'), findsOneWidget);

    await tester.tap(find.byTooltip('Actions for Eat Rite site upkeep').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark inactive'));
    await tester.pumpAndSettle();
    expect(find.text('Project marked inactive'), findsOneWidget);
    expect(find.text('Inactive').hitTestable(), findsWidgets);
  });

  testWidgets('reference links check the address, then save', (tester) async {
    await openRow(tester, 'Projects', 'Eat Rite site upkeep');
    await tester.tap(find.text('References'));
    await tester.pumpAndSettle();
    expect(find.text('Upkeep brief'), findsOneWidget);

    await tester.tap(find.byTooltip('New link'));
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['javascript:alert(1)']);
    expect(find.text('Enter a link starting with https://'), findsOneWidget);

    await fillSheetAndSave(tester, ['https://figma.com/eat-rite', 'Designs']);
    expect(find.text('Link added'), findsOneWidget);
    expect(find.text('Designs'), findsOneWidget);
  });

  testWidgets('deleting from the project page closes it', (tester) async {
    await openRow(tester, 'Projects', 'Testing site');
    await tester.tap(find.byTooltip('Actions for Testing site').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Project deleted'), findsOneWidget);
    expect(find.text('Project Details'), findsNothing);
    expect(find.text('Testing site').hitTestable(), findsNothing);
  });

  testWidgets('a client page lists their projects and adds one', (
    tester,
  ) async {
    await openRow(tester, 'Clients', 'Eat Rite');
    expect(find.text('Client Details'), findsOneWidget);
    expect(find.text('Rohan (accounts) · +91 99300 44557'), findsOneWidget);

    await tester.tap(find.text('Projects').last);
    await tester.pumpAndSettle();
    expect(find.text('Eat Rite site upkeep'), findsOneWidget);

    await tester.tap(find.byTooltip('New project for Eat Rite'));
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['Eat Rite app']);
    expect(find.text('Project added'), findsOneWidget);
    expect(find.text('Eat Rite app'), findsOneWidget);
  });

  testWidgets('deleting a client keeps their projects as personal', (
    tester,
  ) async {
    await openRow(tester, 'Clients', 'Hotel Saptagiri');
    await tester.tap(find.byTooltip('Actions for Hotel Saptagiri').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Client deleted'), findsOneWidget);

    await openTab(tester, 'Projects');
    await tester.tap(find.byTooltip('Search projects'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Search projects...'),
      'saptagiri',
    );
    await tester.pumpAndSettle();
    // Both of their projects remain, now labelled Personal.
    expect(find.text('Personal').hitTestable(), findsNWidgets(2));
  });
}
