import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// Settings: the password, deleting the account, and the demo account.
void main() {
  setUpAll(loadFonts);

  FakeServer ownAccount() => FakeServer()
    ..email = 'me@test.dev'
    ..password = 'OldSecret1';

  Future<void> openSettings(WidgetTester tester, FakeServer server) async {
    useSize(tester, const Size(390, 844));
    await signInTo(tester, server);
    await openTab(tester, 'Profile');
    await tester.tap(find.text('Settings').hitTestable());
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String label, String text) async {
    final field = find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Column)),
      matching: find.byType(TextFormField),
    );
    await scrollTo(tester, find.text(label));
    await tester.enterText(field.first, text);
  }

  Future<void> tapButton(WidgetTester tester, String label) async {
    final button = find.widgetWithText(OutlinedButton, label);
    await scrollTo(tester, button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> confirmDelete(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
  }

  testWidgets('a new password needs the old one', (tester) async {
    final server = ownAccount();
    await openSettings(tester, server);
    await type(tester, 'Old password', 'wrong');
    await type(tester, 'New password', 'NewSecret99');
    await type(tester, 'Confirm password', 'NewSecret99');
    await tapButton(tester, 'Change password');
    expect(find.text('The old password is not correct.'), findsOneWidget);
    expect(server.password, 'OldSecret1');

    await type(tester, 'Old password', 'OldSecret1');
    await tapButton(tester, 'Change password');
    expect(find.text('Password changed'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await signOut(tester);
    await fillSignIn(tester, server.email, 'NewSecret99');
    expect(find.text('To-do list'), findsOneWidget);
  });

  testWidgets('after a first password the app asks for it', (tester) async {
    final server = ownAccount()..hasPassword = false;
    await openSettings(tester, server);
    expect(find.text('Old password'), findsNothing);
    await type(tester, 'New password', 'NewSecret99');
    await type(tester, 'Confirm password', 'NewSecret99');
    await tapButton(tester, 'Set password');
    expect(find.text('Password set'), findsOneWidget);
    expect(
      server.requests,
      contains('PUT /auth/password {"password":"NewSecret99"}'),
    );
    expect(find.text('Old password'), findsOneWidget);
    expect(find.text('Your password'), findsOneWidget);
  });

  testWidgets('deleting the account needs the password, then signs out', (
    tester,
  ) async {
    final server = ownAccount();
    await openSettings(tester, server);
    await type(tester, 'Your password', 'wrong');
    await tapButton(tester, 'Delete my account');
    await confirmDelete(tester);
    expect(find.text('The password is not correct.'), findsOneWidget);
    expect(find.text('Your password'), findsOneWidget);

    await type(tester, 'Your password', 'OldSecret1');
    await tapButton(tester, 'Delete my account');
    await confirmDelete(tester);
    expect(find.text('Account deleted'), findsOneWidget);
    expect(find.text('Continue with demo account'), findsOneWidget);
    expect(
      server.requests,
      contains('DELETE /auth/account {"password":"OldSecret1"}'),
    );
  });

  testWidgets('without a password, deleting asks for the email', (
    tester,
  ) async {
    final server = ownAccount()..hasPassword = false;
    await openSettings(tester, server);
    await type(tester, 'Type your email to confirm', 'someone@else.dev');
    await tapButton(tester, 'Delete my account');
    expect(find.text('Type me@test.dev'), findsOneWidget);
    expect(find.text('Delete your account?'), findsNothing);

    await type(tester, 'Type your email to confirm', 'Me@test.dev');
    await tapButton(tester, 'Delete my account');
    await confirmDelete(tester);
    expect(find.text('Account deleted'), findsOneWidget);
    expect(server.requests, contains('DELETE /auth/account {}'));
  });

  testWidgets('an API key is added, shown by its end, replaced and removed', (
    tester,
  ) async {
    final server = ownAccount();
    await openSettings(tester, server);
    await type(tester, 'Gemini API key', 'short');
    await tapButton(tester, 'Save key');
    expect(find.textContaining('This is not a Gemini API key'), findsOneWidget);

    await type(tester, 'Gemini API key', ' first-key-of-the-user-1111 ');
    await tapButton(tester, 'Save key');
    expect(server.assistantKey, 'first-key-of-the-user-1111');
    expect(find.text('Your key is saved. It ends in 1111.'), findsOneWidget);
    expect(find.textContaining('first-key'), findsNothing);

    await tapButton(tester, 'Replace');
    expect(find.textContaining('first-key'), findsNothing);
    await type(tester, 'Gemini API key', 'second-key-of-the-user-2222');
    await tapButton(tester, 'Save key');
    expect(find.text('Your key is saved. It ends in 2222.'), findsOneWidget);

    await tapButton(tester, 'Remove');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.assistantKey, isNotNull);

    await tapButton(tester, 'Remove');
    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pumpAndSettle();
    expect(server.assistantKey, isNull);
    expect(find.text('Gemini API key'), findsOneWidget);
  });

  testWidgets('the demo account can not be changed', (tester) async {
    const why = 'Everyone shares the demo account, so this is off.';
    await openSettings(tester, FakeServer());
    // Email, password and delete
    expect(find.text(why), findsNWidgets(3));
    for (final label in [
      'Change email',
      'Change password',
      'Delete my account',
    ]) {
      final button = find.widgetWithText(OutlinedButton, label);
      expect(tester.widget<OutlinedButton>(button).enabled, isFalse);
    }

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text(why).hitTestable(), findsOneWidget);
  });
}
