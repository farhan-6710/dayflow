import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_bottom_nav.dart';
import 'package:dayflow/features/auth/sign_in_screen.dart';

import 'helpers.dart';

/// The bottom bar in portrait, and the menu that replaces it in landscape.
void main() {
  setUpAll(loadFonts);

  Future<void> openFromMenu(WidgetTester tester, String label) async {
    await tester.tap(find.byTooltip('Open menu').hitTestable());
    await tester.pumpAndSettle();
    final row = find.descendant(
      of: find.byType(Drawer),
      matching: find.text(label),
    );
    await tester.scrollUntilVisible(
      row,
      60,
      scrollable: find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  for (final (name, size) in [
    ('small phone', const Size(640, 310)),
    ('phone', const Size(844, 390)),
    ('tablet', const Size(1024, 768)),
  ]) {
    testWidgets('a $name in landscape reaches every page by the menu', (
      tester,
    ) async {
      useSize(tester, size);
      await enterApp(tester);
      expect(find.byType(AppBottomNav), findsNothing);
      for (final (label, onPage) in [
        ('My Calendar', find.byTooltip('Search tasks')),
        ('Projects', find.byTooltip('Search projects')),
        ('Reminders', find.bySemanticsLabel('New reminder')),
        ('View profile', find.text('Display name')),
        ('Home', find.text('Up next today')),
      ]) {
        await openFromMenu(tester, label);
        expect(onPage.hitTestable(), findsWidgets);
      }
      await openFromMenu(tester, 'Settings');
      expect(find.text('Appearance'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await openFromMenu(tester, 'Sign out');
      expect(find.byType(SignInScreen), findsOneWidget);
    });
  }

  testWidgets('turning the phone keeps the page and its search', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'Projects');
    await tester.tap(find.byTooltip('Search projects'));
    await tester.pumpAndSettle();
    final search = find.widgetWithText(TextField, 'Search projects...');
    await tester.enterText(search, 'saptagiri');
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNav), findsNothing);
    expect(find.text('saptagiri').hitTestable(), findsOneWidget);

    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(find.byType(AppBottomNav), findsOneWidget);
    expect(find.text('saptagiri').hitTestable(), findsOneWidget);
    expect(find.text('Testing site').hitTestable(), findsNothing);
  });

  testWidgets('the menu says what is going on and switches the theme', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await tester.tap(find.byTooltip('Open menu').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('1 left today'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('1 of 2 done'),
      ),
      findsOneWidget,
    );
    expect(find.text('1 overdue'), findsOneWidget);
    expect(find.text('13 active'), findsOneWidget);

    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('1 overdue'));
    expect(Theme.of(context).brightness, Brightness.dark);

    await tester.tap(find.byTooltip('Close menu'));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);
  });
}
