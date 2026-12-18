import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_services.dart';
import 'helpers.dart';

/// The client portal, opened from More as the sample client Eat Rite.
void main() {
  setUpAll(loadFonts);

  Future<void> enterPortal(
    WidgetTester tester, {
    Size? size,
    FakeServer? server,
  }) async {
    useSize(tester, size ?? const Size(390, 844));
    await enterApp(tester, server: server);
    await openTab(tester, 'More');
    await scrollTo(tester, find.text('Client Portal'));
    await tester.tap(find.text('Client Portal').hitTestable());
    await tester.pumpAndSettle();
  }

  testWidgets('More opens the portal on its dashboard', (tester) async {
    await enterPortal(tester);
    expect(
      find.text('Projects and activities shared with you.'),
      findsOneWidget,
    );
    expect(find.text('Meetings completed'), findsOneWidget);
  });

  testWidgets('every portal tab renders on a small phone', (tester) async {
    await enterPortal(tester, size: const Size(310, 640));
    for (final tab in ['Projects', 'More', 'Home']) {
      await openTab(tester, tab);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the portal shows only the client\'s projects', (tester) async {
    await enterPortal(tester);
    await openTab(tester, 'Projects');
    expect(find.text('Eat Rite site upkeep').hitTestable(), findsOneWidget);
    expect(find.text('Testing site').hitTestable(), findsNothing);
  });

  testWidgets('a client raises a task and edits only their own', (
    tester,
  ) async {
    await enterPortal(tester);
    await openTab(tester, 'Projects');
    await tester.tap(find.text('Eat Rite site upkeep').hitTestable());
    await tester.pumpAndSettle();
    // Raised by the workspace, so read-only here.
    await scrollTo(tester, find.text('Add the gift card page'));
    expect(find.byTooltip('Actions for Add the gift card page'), findsNothing);
    // Raised by the client, so editable.
    await scrollTo(tester, find.text('Fix the menu PDF link'));
    expect(find.byTooltip('Actions for Fix the menu PDF link'), findsOneWidget);

    await scrollTo(tester, find.byTooltip('New task'));
    await tester.tap(find.byTooltip('New task'));
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['Add a holiday banner']);
    expect(find.text('Task added'), findsOneWidget);
    await scrollTo(tester, find.text('Add a holiday banner'));
    expect(find.textContaining('Raised by you'), findsWidgets);
  });

  testWidgets('an account that is no client is told what to do', (
    tester,
  ) async {
    await enterPortal(tester, server: FakeServer()..isClient = false);
    expect(
      find.text("This account isn't linked to a client").hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets('portal Analytics counts the client\'s activities', (
    tester,
  ) async {
    await enterPortal(tester);
    await openTab(tester, 'More');
    await tester.tap(find.text('Analytics').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Activities by status'), findsOneWidget);
    expect(find.text('All activities'), findsOneWidget);
  });

  testWidgets('Workspace Portal goes back to the workspace', (tester) async {
    await enterPortal(tester);
    await openTab(tester, 'More');
    await scrollTo(tester, find.text('Workspace Portal'));
    await tester.tap(find.text('Workspace Portal').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Todo list'), findsOneWidget);
  });
}
