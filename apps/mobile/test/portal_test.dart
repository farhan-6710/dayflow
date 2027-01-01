import 'package:dayflow/data/portal_store.dart';
import 'package:dayflow/models/app_portal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// The client portal: who gets in, what a client may change, and the way back.
void main() {
  setUpAll(loadFonts);

  Future<FakeServer> openPortal(
    WidgetTester tester, {
    bool isClient = true,
    String? failing,
  }) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer()
      ..isClient = isClient
      ..failing = failing;
    await startApp(tester, server: server);
    await tester.tap(find.text('Client portal'));
    await tester.pumpAndSettle();
    final demo = find.text('Continue with demo account');
    await scrollTo(tester, demo);
    await tester.tap(demo);
    await tester.pumpAndSettle();
    return server;
  }

  testWidgets('a client sees what is shared, and adds a task as the client', (
    tester,
  ) async {
    final server = await openPortal(tester);
    expect(find.text('Shared by Asha'), findsOneWidget);

    await tester.tap(find.text('Shared by Asha'));
    await tester.pumpAndSettle();
    // The freelancer's tasks on the project, only to read
    expect(find.text('Reply to client emails'), findsOneWidget);
    expect(find.byTooltip('Actions for Reply to client emails'), findsNothing);
    await tester.tap(find.bySemanticsLabel('New task'));
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['Send the new logo']);
    expect(
      server.requests.lastWhere((r) => r.startsWith('POST /activities/tasks')),
      contains('"raised_by":"client"'),
    );
    expect(find.text('Send the new logo'), findsWidgets);
    // Theirs to change, unlike what the freelancer added
    expect(find.byTooltip('Actions for Send the new logo'), findsWidgets);
    expect(find.byTooltip('Actions for Add the gift card page'), findsNothing);
  });

  testWidgets('without access it says so, and opens once there is access', (
    tester,
  ) async {
    final server = await openPortal(tester, isClient: false);
    expect(find.text("This account isn't linked to a client"), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Still no access'), findsOneWidget);

    server.isClient = true;
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Shared by Asha'), findsOneWidget);
  });

  testWidgets('a failed check is not "no access"', (tester) async {
    final server = await openPortal(tester, failing: 'POST /portal-access');
    expect(find.text("This account isn't linked to a client"), findsNothing);
    server
      ..failing = null
      ..isClient = true;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Shared by Asha'), findsOneWidget);
  });

  testWidgets('access taken away closes an open project', (tester) async {
    final server = await openPortal(tester);
    await tester.tap(find.text('Shared by Asha'));
    await tester.pumpAndSettle();
    server.isClient = false;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text("This account isn't linked to a client"), findsOneWidget);
  });

  testWidgets('the menu leads to the workspace and back', (tester) async {
    await openPortal(tester);
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My workspace'));
    await tester.pumpAndSettle();
    expect(portal.value, AppPortal.workspace);
    expect(find.text('Reminders'), findsWidgets);

    await tester.tap(find.byTooltip('Open menu').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Client portal'));
    await tester.pumpAndSettle();
    expect(find.text('Shared by Asha'), findsOneWidget);
  });
}
