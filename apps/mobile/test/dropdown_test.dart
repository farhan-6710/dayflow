import 'package:dayflow/widgets/menus/app_dropdown_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// The menu that every three dots and every dropdown field opens.
void main() {
  setUpAll(loadFonts);

  testWidgets('back closes a menu and keeps the page', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'Projects');
    await tester.tap(find.text('Eat Rite site upkeep').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Actions for Eat Rite site upkeep').last);
    await tester.pumpAndSettle();
    expect(find.byType(AppDropdownPanel), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AppDropdownPanel), findsNothing);
    expect(find.byTooltip('Back').hitTestable(), findsOneWidget);
  });

  testWidgets('a menu stays on the smallest screen', (tester) async {
    useSize(tester, const Size(310, 640));
    await enterApp(tester);
    await openTab(tester, 'Reminders');
    // `.last`: Home also lists it, behind this tab
    final menu = find.byTooltip('Actions for Lunch Time').last;
    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
    final panel = tester.getRect(find.byType(AppDropdownPanel));
    expect(
      (Offset.zero & const Size(310, 640)).expandToInclude(panel).size,
      const Size(310, 640),
    );
    expect(panel.overlaps(tester.getRect(menu)), isFalse);
  });

  testWidgets('a dropdown field shows what was picked', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await tester.tap(find.bySemanticsLabel('New task').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('To do').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('In progress').last);
    await tester.pumpAndSettle();
    expect(find.byType(AppDropdownPanel), findsNothing);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('In progress'),
      ),
      findsOneWidget,
    );
  });
}
