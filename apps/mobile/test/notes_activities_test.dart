import 'package:dayflow/widgets/saving_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// Project notes and client activities.
void main() {
  setUpAll(loadFonts);

  Future<void> openProject(
    WidgetTester tester,
    String tab, {
    FakeServer? server,
  }) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester, server: server);
    await openTab(tester, 'Projects');
    await tester.tap(find.text('Eat Rite site upkeep').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text(tab).last);
    await tester.pumpAndSettle();
  }

  testWidgets('a note previews its Markdown and saves edits', (tester) async {
    await openProject(tester, 'Notes');
    await tester.tap(find.text('Monthly upkeep checklist'));
    await tester.pumpAndSettle();
    expect(find.text('Every month'), findsOneWidget); // The rendered heading.
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Markdown'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '## Renamed plan');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Note saved'), findsOneWidget);

    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.text('Renamed plan'), findsOneWidget);
  });

  testWidgets('a note that is being deleted shows a spinner', (tester) async {
    final server = FakeServer();
    await openProject(tester, 'Notes', server: server);
    server.delay = const Duration(seconds: 1);
    final bin = find.byTooltip('Delete Monthly upkeep checklist');
    await tester.tap(bin);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(RowSpinner), findsOneWidget);
    expect(bin, findsNothing);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Note deleted'), findsOneWidget);
    expect(find.text('Monthly upkeep checklist'), findsNothing);
  });

  testWidgets('leaving a changed note asks first', (tester) async {
    await openProject(tester, 'Notes');
    await tester.tap(find.bySemanticsLabel('New note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Draft');
    await tester.pump();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
    await tester.pumpAndSettle();
    expect(find.text('Monthly upkeep checklist'), findsOneWidget);
    expect(find.text('Draft'), findsNothing);
  });

  testWidgets('a project task can be added and completed', (tester) async {
    await openProject(tester, 'Activities');
    expect(find.text('Add the gift card page'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('New task').hitTestable());
    await tester.pumpAndSettle();
    await fillSheetAndSave(tester, ['Send the invoice']);
    expect(find.text('Task added'), findsOneWidget);

    await scrollTo(tester, find.byTooltip('Actions for Send the invoice'));
    await tester.tap(find.byTooltip('Actions for Send the invoice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark completed'));
    await tester.pumpAndSettle();
    expect(find.text('Marked as completed'), findsOneWidget);
  });

  testWidgets('an open meeting can be joined, a finished one not', (
    tester,
  ) async {
    await openProject(tester, 'Activities');
    await tester.tap(find.text('Meetings'));
    await tester.pumpAndSettle();
    expect(find.text('Holiday menu review'), findsOneWidget);
    expect(find.text('Join'), findsOneWidget);

    await tester.tap(find.byTooltip('Actions for Holiday menu review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark completed'));
    await tester.pumpAndSettle();
    expect(find.text('Join'), findsNothing);
  });

  testWidgets('the tabs stay in place when the + button goes', (tester) async {
    await openProject(tester, 'Activities');
    final before = tester.getTopLeft(find.text('Meetings'));
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('New task').hitTestable(), findsNothing);
    expect(tester.getTopLeft(find.text('Meetings')), before);
  });
}
