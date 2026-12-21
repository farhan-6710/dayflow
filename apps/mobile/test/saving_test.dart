import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/widgets/busy_area.dart';

import 'helpers.dart';

/// What shows while a change is on its way to the server.
void main() {
  setUpAll(loadFonts);

  Future<FakeServer> openReminders(WidgetTester tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await openTab(tester, 'Reminders');
    server.delay = const Duration(seconds: 1);
    return server;
  }

  testWidgets('a delete fades its row, spins, and tells how it went', (
    tester,
  ) async {
    await openReminders(tester);
    if (find
        .byTooltip('Actions for Lunch Time')
        .hitTestable()
        .evaluate()
        .isEmpty) {
      await tester.ensureVisible(find.byTooltip('Actions for Lunch Time'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byTooltip('Actions for Lunch Time').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Deleting reminder'), findsOneWidget);
    expect(find.text('Lunch Time'), findsWidgets);
    expect(find.byType(RowSpinner), findsWidgets);
    expect(find.byTooltip('Actions for Lunch Time'), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Reminder deleted'), findsOneWidget);
    expect(find.byType(RowSpinner), findsNothing);
    expect(find.text('Lunch Time'), findsNothing);
  });

  testWidgets('a failed delete brings the row back and says why', (
    tester,
  ) async {
    final server = await openReminders(tester);
    server.failing = 'DELETE /reminders';
    await rowAction(tester, 'Lunch Time', 'Delete');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('The server said no.'), findsOneWidget);
    expect(
      find.byTooltip('Actions for Lunch Time').hitTestable(),
      findsWidgets,
    );
  });

  testWidgets('a form says what it saves, then closes', (tester) async {
    await openReminders(tester);
    await tester.tap(find.bySemanticsLabel('New reminder').hitTestable());
    await tester.pumpAndSettle();
    final title = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(title.first, 'Water plants');
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Adding reminder'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Reminder added'), findsOneWidget);
    expect(find.text('Adding reminder'), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);
  });
}
