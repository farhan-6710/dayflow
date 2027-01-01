import 'package:dayflow/features/dashboard/todo_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// Sign in, and todos and tasks on Home.
void main() {
  setUpAll(loadFonts);

  testWidgets('the demo account signs in', (tester) async {
    useSize(tester, const Size(390, 844));
    await startApp(tester);
    final fields = find.byType(TextFormField);

    await tester.enterText(fields.at(0), 'dayflow.demo@gmail.com');
    await tester.enterText(fields.at(1), 'Dayflow@1234');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('To-do list'), findsOneWidget);
  });

  testWidgets('todos tick, and new ones join the list', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await scrollTo(tester, find.bySemanticsLabel('New todo'));
    await tester.tap(find.bySemanticsLabel('New todo'));
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['Book a dentist visit', 'Before Friday']);
    expect(find.text('Todo added'), findsOneWidget);
    // The toast covers the last rows for a moment
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Book a dentist visit'));
    expect(find.text('Book a dentist visit').hitTestable(), findsOneWidget);

    // A ticked todo leaves the open ones, and shows on request
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text('Book a dentist visit'),
          matching: find.byType(TodoRow),
        ),
        matching: find.byType(Checkbox),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Book a dentist visit'), findsNothing);
    await tester.tap(find.text('Show 2 done'));
    await tester.pumpAndSettle();
    expect(find.text('Book a dentist visit'), findsOneWidget);
  });

  testWidgets('a task ticked on Home is done and leaves the list', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    final box = find.bySemanticsLabel('Reply to client emails').first;
    await tester.tap(box);
    await tester.pumpAndSettle();
    expect(find.text('Marked as done'), findsOneWidget);
    // The whole task is sent, so nothing that Home hides gets lost
    final sent = server.requests.firstWhere((r) => r.startsWith('PUT /tasks'));
    expect(sent, contains('"status":"done"'));
    expect(sent, contains('"due_time":"9:30 PM"'));
    expect(find.text('2 of 2 done today'), findsOneWidget);
    expect(find.text('All done for today.'), findsOneWidget);
  });
}
