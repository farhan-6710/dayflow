import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_opener.dart';
import 'package:dayflow/app/opener_mark.dart';
import 'package:dayflow/theme/app_theme.dart';

import 'helpers.dart';

/// The opening animation and the forms of the sign-in screen.
void main() {
  setUpAll(loadFonts);

  testWidgets('the opener covers the app, opens, and goes away', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const AppOpener(child: Text('App')),
        ),
      );
      // The logo is read from the disk, so wait for real until it is there
      await precacheImage(
        tester
            .widget<Image>(
              find.descendant(
                of: find.byType(OpenerMark),
                matching: find.byType(Image),
              ),
            )
            .image,
        tester.element(find.byType(OpenerMark)),
      );
    });
    await tester.pump();
    expect(find.byType(OpenerMark), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byType(OpenerMark), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(OpenerMark), findsNothing);
    expect(find.text('App'), findsOneWidget);
  });

  testWidgets('a wrong password says so above the button', (tester) async {
    useSize(tester, const Size(390, 844));
    await startApp(tester);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'someone@example.com');
    await tester.enterText(fields.at(1), 'wrong');
    final button = find.widgetWithText(FilledButton, 'Sign in');
    await scrollTo(tester, button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Invalid login credentials'), findsOneWidget);
  });

  testWidgets('the email stays from form to form, and back returns', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    await startApp(tester);
    await tester.enterText(find.byType(TextFormField).first, 'me@example.com');
    final create = find.text('Create an account');
    await scrollTo(tester, create);
    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('me@example.com'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsNothing);
    expect(find.text('me@example.com'), findsOneWidget);
  });
}
