import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// What the app does when the server says no.
void main() {
  setUpAll(loadFonts);

  testWidgets('a project that could not be deleted stays', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer()..failing = 'DELETE /projects';
    await enterApp(tester, server: server);
    await openTab(tester, 'Projects');
    await rowAction(tester, 'Testing site', 'Delete');
    expect(find.text('The server said no.'), findsOneWidget);
    expect(find.text('Testing site').hitTestable(), findsOneWidget);
  });

  testWidgets('a list that did not load says so', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer()..failing = 'GET /projects';
    await enterApp(tester, server: server);
    await openTab(tester, 'Projects');
    expect(find.text('The server said no.').hitTestable(), findsOneWidget);
    // Nothing that looks like an empty list
    expect(find.text('No projects here.'), findsNothing);
    expect(find.text('Your projects').hitTestable(), findsNothing);

    server.failing = null;
    await tester.tap(find.text('Try again').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Testing site').hitTestable(), findsOneWidget);
  });

  testWidgets('a note that could not be saved keeps its text', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer()..failing = 'POST /notes';
    await enterApp(tester, server: server);
    await openTab(tester, 'Projects');
    await tester.tap(find.text('Eat Rite site upkeep').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notes').last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('New note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Draft');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('The server said no.'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
  });

  testWidgets('signing out tells the server and returns to sign in', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await signOut(tester);
    expect(server.requests, contains('POST /auth/logout'));
    expect(find.text('Continue with demo account'), findsOneWidget);
  });

  testWidgets('a form that could not be saved stays open', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer()..failing = 'POST /tasks';
    await enterApp(tester, server: server);
    await openTab(tester, 'My Calendar');
    await tester.tap(find.bySemanticsLabel('Add task').hitTestable());
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['Call the printer']);
    expect(find.text('The server said no.').hitTestable(), findsOneWidget);
    expect(find.text('Call the printer'), findsOneWidget);

    server.failing = null;
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Task added'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('a session that ended goes back to sign in', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await openTab(tester, 'Projects');
    await tester.tap(find.text('Eat Rite site upkeep').hitTestable());
    await tester.pumpAndSettle();

    server.hasEndedSession = true;
    await tester.tap(find.byTooltip('Actions for Eat Rite site upkeep').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark inactive'));
    await tester.pumpAndSettle();
    // The project page is gone, and not only covered
    expect(find.text('Details'), findsNothing);
    expect(find.text('Continue with demo account'), findsOneWidget);
  });
}
