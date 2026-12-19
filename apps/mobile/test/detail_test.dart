import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Project pages, opened from the list.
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
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('Active, for Eat Rite'), findsOneWidget);

    await tester.tap(find.byTooltip('Actions for Eat Rite site upkeep').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark inactive'));
    await tester.pumpAndSettle();
    expect(find.text('Marked inactive'), findsOneWidget);
    expect(find.text('Inactive, for Eat Rite'), findsOneWidget);
  });

  testWidgets('reference links check the address, then save', (tester) async {
    await openRow(tester, 'Projects', 'Eat Rite site upkeep');
    await tester.tap(find.text('References'));
    await tester.pumpAndSettle();
    expect(find.text('Upkeep brief'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('New link'));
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
    expect(find.text('Details'), findsNothing);
    expect(find.text('Testing site').hitTestable(), findsNothing);
  });
}
