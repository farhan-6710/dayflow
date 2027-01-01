import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// Profile and Settings.
void main() {
  setUpAll(loadFonts);

  testWidgets('a new display name shows in the menu', (tester) async {
    useSize(tester, const Size(390, 844));
    await signInTo(tester, FakeServer()..email = 'me@test.dev');
    await openTab(tester, 'Profile');
    await tester.enterText(find.byType(TextFormField), 'Farah Khan');
    await scrollTo(tester, find.text('Save profile'));
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile updated'), findsOneWidget);

    await tester.tap(find.byTooltip('Open menu').hitTestable());
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Farah Khan'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('page transitions are saved to the account', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await openTab(tester, 'Profile');
    await tester.tap(find.text('Settings').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Page transitions'));
    await tester.pumpAndSettle();
    expect(server.settings, {'page_transitions': false});
  });
}
