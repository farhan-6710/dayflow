import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// A task can be for a client, and the calendar can show one client's tasks.
void main() {
  setUpAll(loadFonts);

  testWidgets('the filter shows only one client\'s tasks', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'Tasks');
    expect(find.text('Plan tomorrow').hitTestable(), findsOneWidget);
    await tester.tap(find.byTooltip('Filter by client'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eat Rite').last);
    await tester.pumpAndSettle();
    expect(find.text('Reply to client emails').hitTestable(), findsOneWidget);
    expect(find.text('Plan tomorrow').hitTestable(), findsNothing);
  });

  testWidgets('a new task is saved with its client', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await openTab(tester, 'Tasks');
    await tester.tap(find.byTooltip('Filter by client'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hotel Saptagiri').last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Add task').hitTestable());
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Hotel Saptagiri'),
      ),
      findsOneWidget,
    );
    await fillSheetAndSave(tester, ['Send report']);
    expect(
      server.requests.where((name) => name.startsWith('POST /tasks')).single,
      contains('"client_id":"c3"'),
    );
  });
}
