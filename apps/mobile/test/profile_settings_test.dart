import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Profile and Settings.
void main() {
  setUpAll(loadFonts);

  Future<void> openProfile(WidgetTester tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'Profile');
  }

  Future<void> openSettings(WidgetTester tester) async {
    await openProfile(tester);
    await tester.tap(find.text('Settings').hitTestable());
    await tester.pumpAndSettle();
  }

  testWidgets('a new display name shows in the menu', (tester) async {
    await openProfile(tester);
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

  testWidgets('a changed password is the one sign in accepts', (tester) async {
    await openSettings(tester);
    await scrollTo(tester, find.text('Change password'));
    await tester.enterText(
      find
          .descendant(
            of: find.byType(Form).last,
            matching: find.byType(TextFormField),
          )
          .first,
      'NewSecret99',
    );
    await tester.enterText(
      find
          .descendant(
            of: find.byType(Form).last,
            matching: find.byType(TextFormField),
          )
          .last,
      'NewSecret99',
    );
    await tester.tap(find.text('Change password'));
    await tester.pumpAndSettle();
    expect(find.text('Password changed'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await signOut(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'dayflow.demo@gmail.com');
    await tester.enterText(fields.at(1), 'NewSecret99');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('To-do list'), findsOneWidget);
  });

  testWidgets('Settings switches to dark mode', (tester) async {
    await openSettings(tester);
    await tester.tap(find.bySemanticsLabel('Dark theme'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Appearance').last);
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('page transitions keep the settings only web shows', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await openTab(tester, 'Profile');
    await tester.tap(find.text('Settings').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Page transitions'));
    await tester.pumpAndSettle();
    expect(server.settings, {
      'page_transitions': false,
      'in_app_reminders': true,
      'email_updates': false,
      'desktop_alerts': true,
      'weekly_digest': false,
    });
  });
}
