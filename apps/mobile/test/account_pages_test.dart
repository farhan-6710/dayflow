import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Notifications, Analytics, Account and Settings.
void main() {
  setUpAll(loadFonts);

  Future<void> openMoreRow(WidgetTester tester, String row) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'More');
    await tester.tap(find.text(row).hitTestable());
    await tester.pumpAndSettle();
  }

  testWidgets('the bell opens Notifications and Mark read clears one', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await tester.tap(find.byTooltip('Notifications, 3 unread'));
    await tester.pumpAndSettle();
    expect(find.text('Lunch Time'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Mark Lunch Time read'));
    await tester.pumpAndSettle();
    expect(find.text('Marked as read'), findsOneWidget);
    expect(find.text('Lunch Time'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Notifications, 2 unread'), findsOneWidget);
  });

  testWidgets('Analytics shows task and note totals', (tester) async {
    await openMoreRow(tester, 'Analytics');
    expect(find.text('Completion rate'), findsOneWidget);
    expect(find.text('Tasks by status'), findsOneWidget);
    await scrollTo(tester, find.text('Notes per project'));
    expect(find.text('Eat Rite site upkeep'), findsOneWidget);
  });

  testWidgets('a new display name shows on Home', (tester) async {
    await openMoreRow(tester, 'Account');
    await tester.enterText(find.byType(TextFormField), 'Farah Khan');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile updated'), findsOneWidget);

    await scrollTo(tester, find.text('Dashboard'));
    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Farah Khan').hitTestable(), findsOneWidget);
  });

  testWidgets('a changed password is the one sign in accepts', (tester) async {
    await openMoreRow(tester, 'Settings');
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
    await tester.tap(find.byTooltip('Open menu').hitTestable().first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'dayflow.demo@gmail.com');
    await tester.enterText(fields.at(1), 'NewSecret99');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Todo list'), findsOneWidget);
  });

  testWidgets('Settings switches to dark mode', (tester) async {
    await openMoreRow(tester, 'Settings');
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Appearance'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
