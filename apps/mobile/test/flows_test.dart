import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app.dart';

import 'helpers.dart';

/// Sign in, todos and the time tracker.
void main() {
  setUpAll(loadFonts);

  testWidgets('sign in accepts only the demo account', (tester) async {
    useSize(tester, const Size(390, 844));
    await tester.pumpWidget(const DayFlowApp());
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);

    await tester.enterText(fields.at(0), 'someone@else.com');
    await tester.enterText(fields.at(1), 'nope');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(
      find.text('Wrong email or password. Try the demo account.'),
      findsOneWidget,
    );

    await tester.enterText(fields.at(0), 'dayflow.demo@gmail.com');
    await tester.enterText(fields.at(1), 'Dayflow@1234');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Todo list'), findsOneWidget);
  });

  testWidgets('todos tick, and new ones join the list', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await scrollTo(tester, find.byTooltip('New todo'));
    await tester.tap(find.byTooltip('New todo'));
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['Book a dentist visit', 'Before Friday']);
    expect(find.text('Todo added'), findsOneWidget);
    await scrollTo(tester, find.text('Book a dentist visit'));
    expect(find.text('Book a dentist visit').hitTestable(), findsOneWidget);

    final firstBox = find.byType(Checkbox).first;
    await scrollTo(tester, firstBox);
    await tester.tap(firstBox);
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(firstBox).value, isTrue);
  });

  testWidgets('the time tracker starts, pauses and resets', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    final start = find.text('Start');
    await scrollTo(tester, start);
    await tester.tap(start);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Pause'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(find.text('00:00:00'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });
}
