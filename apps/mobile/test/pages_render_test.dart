import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Every page opened on top renders on the smallest phone, in dark and with
/// large text. Any layout overflow fails the test.
void main() {
  setUpAll(loadFonts);

  Future<void> open(WidgetTester tester, String tab, String row) async {
    await openTab(tester, tab);
    // `.last`: the same text can sit on a hidden tab (a project's client).
    await scrollTo(tester, find.text(row).last);
    await tester.tap(find.text(row).hitTestable());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Back').hitTestable().last);
    await tester.pumpAndSettle();
  }

  for (final textScale in [1.0, 1.3]) {
    testWidgets('pages on top render at 310 wide, text x$textScale', (
      tester,
    ) async {
      useSize(tester, const Size(310, 640));
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await enterApp(tester);
      await openTab(tester, 'More');
      await scrollTo(tester, find.text('Dark'));
      await tester.tap(find.text('Dark').hitTestable());
      await tester.pumpAndSettle();

      await open(tester, 'Projects', 'Eat Rite site upkeep');
      for (final section in ['Notes', 'References', 'Activities', 'Chat']) {
        // Tabs scroll sideways on a narrow phone.
        await tester.ensureVisible(find.text(section).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text(section).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await back(tester);

      await open(tester, 'Clients', 'Eat Rite');
      for (final section in ['Projects', 'Activities', 'Private notes']) {
        // Tabs scroll sideways on a narrow phone.
        await tester.ensureVisible(find.text(section).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text(section).last);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await back(tester);

      for (final row in ['Analytics', 'Notifications', 'Account', 'Settings']) {
        await open(tester, 'More', row);
        await back(tester);
      }
    });
  }
}
