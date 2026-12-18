import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_services.dart';
import 'helpers.dart';

/// What the app does when the server says no, and what its saves send.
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
    final server = FakeServer()..failing = 'GET /clients';
    await enterApp(tester, server: server);
    await openTab(tester, 'Clients');
    expect(find.textContaining('Could not load your clients'), findsOneWidget);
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
    await tester.tap(find.byTooltip('New note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Draft');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('The server said no.'), findsOneWidget);
    expect(find.text('Draft'), findsOneWidget);
  });

  testWidgets('a new name keeps the picture set on web', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await openTab(tester, 'More');
    await tester.tap(find.text('Account').hitTestable());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Farah Khan');
    await tester.tap(find.text('Save profile'));
    await tester.pumpAndSettle();
    expect(server.profile['display_name'], 'Farah Khan');
    expect(server.profile['avatar_url'], 'https://example.com/me.png');
  });

  testWidgets('signing out leaves nothing of the account', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await tester.tap(find.byTooltip('Open menu').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(server.requests.last, 'POST /auth/logout');
    expect(find.text('Continue with demo account'), findsOneWidget);
  });
}
