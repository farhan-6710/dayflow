import 'package:dayflow/features/dashboard/empty_slot.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// Home for someone who just signed up.
void main() {
  setUpAll(loadFonts);

  testWidgets('every empty card says what to add, on a small phone', (
    tester,
  ) async {
    useSize(tester, const Size(310, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await enterApp(tester, server: FakeServer()..clear());
    expect(tester.takeException(), isNull);
    for (final thing in ['task', 'to-do', 'project', 'reminder']) {
      expect(find.text('Add your first $thing'), findsOneWidget);
    }
    expect(find.bySemanticsLabel('New task'), findsNothing);
  });

  for (final (title, form) in [
    ('Add your first task', 'New task'),
    ('Add your first project', 'New project'),
    ('Add your first reminder', 'New reminder'),
  ]) {
    testWidgets('"$title" opens its form', (tester) async {
      useSize(tester, const Size(390, 844));
      await enterApp(tester, server: FakeServer()..clear());
      await scrollTo(tester, find.text(title));
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();
      expect(find.text(form), findsOneWidget);
    });
  }

  testWidgets('the first to-do takes the place of the empty slot', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester, server: FakeServer()..clear());
    await scrollTo(tester, find.text('Add your first to-do'));
    await tester.tap(find.text('Add your first to-do'));
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['Buy paper']);
    expect(find.text('Buy paper'), findsOneWidget);
    expect(find.text('Add your first to-do'), findsNothing);
    expect(find.bySemanticsLabel('New todo'), findsOneWidget);
    expect(find.byType(EmptySlot), findsNWidgets(3));
  });
}
