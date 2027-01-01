import 'package:dayflow/features/dashboard/todo_row.dart';
import 'package:dayflow/features/reminders/reminder_menu.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// What a save sends to the server.
void main() {
  setUpAll(loadFonts);

  testWidgets('a new name keeps the picture set on web', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer()..email = 'me@test.dev';
    await signInTo(tester, server);
    await openTab(tester, 'Profile');
    await tester.enterText(find.byType(TextFormField), 'Farah Khan');
    await scrollTo(tester, find.text('Save profile'));
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();
    expect(server.profile['display_name'], 'Farah Khan');
    expect(server.profile['avatar_url'], 'https://example.com/me.png');
  });

  testWidgets('a status change sends only the status', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    final box = find.descendant(
      of: find.byType(TodoRow),
      matching: find.byType(Checkbox),
    );
    await scrollTo(tester, box.first);
    await tester.tap(box.first);
    await tester.pumpAndSettle();
    expect(server.requests, contains('PATCH /todos/d1 {"status":"completed"}'));

    await openTab(tester, 'Projects');
    await tester.tap(find.text('Eat Rite site upkeep').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activities').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Actions for Add the gift card page'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark completed'));
    await tester.pumpAndSettle();
    expect(
      server.requests,
      contains('PATCH /activities/tasks/a1 {"status":"completed"}'),
    );
    expect(server.requests.where((name) => name.startsWith('PUT')), isEmpty);
  });

  testWidgets('tasks and reminders can be changed on Home', (tester) async {
    useSize(tester, const Size(390, 1600));
    final server = FakeServer();
    await enterApp(tester, server: server);
    // Which reminder comes first depends on the time of day
    final first = tester.widget<ReminderMenu>(
      find.byType(ReminderMenu).hitTestable().first,
    );
    final reminder = first.reminder.title;
    await rowAction(tester, reminder, 'Edit');
    expect(find.text('Edit reminder'), findsOneWidget);
    Navigator.of(tester.element(find.text('Edit reminder'))).pop();
    await tester.pumpAndSettle();

    await rowAction(tester, reminder, 'Delete');
    await rowAction(tester, 'Reply to client emails', 'Delete');
    final deletes = server.requests.where((name) => name.startsWith('DELETE'));
    expect(deletes, [
      startsWith('DELETE /reminders/'),
      startsWith('DELETE /tasks/'),
    ]);
  });
}
