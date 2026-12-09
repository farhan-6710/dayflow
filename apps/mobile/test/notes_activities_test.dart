import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Notes, client activities and the client Conversation.
void main() {
  setUpAll(loadFonts);

  Future<void> openProject(WidgetTester tester, String tab) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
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

  testWidgets('leaving a changed note asks first', (tester) async {
    await openProject(tester, 'Notes');
    await tester.tap(find.byTooltip('New note'));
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

    await tester.tap(find.byTooltip('New task'));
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

  testWidgets('the kind tabs show meetings and calls', (tester) async {
    await openProject(tester, 'Activities');
    await tester.tap(find.text('Meetings'));
    await tester.pumpAndSettle();
    expect(find.text('Holiday menu review'), findsOneWidget);
    await tester.tap(find.text('Calls'));
    await tester.pumpAndSettle();
    expect(find.text('Check-in call with Mukta'), findsOneWidget);
  });

  testWidgets('the Conversation sends and edits messages', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'Clients');
    await tester.tap(find.text('Eat Rite').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Conversation'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'Invoice sent today');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(find.text('Message sent'), findsOneWidget);
    expect(find.text('Invoice sent today'), findsOneWidget);

    await tester.tap(find.byTooltip('Actions for this message').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Invoice paid');
    await tester.tap(find.byTooltip('Save message'));
    await tester.pumpAndSettle();
    expect(find.text('Invoice paid'), findsOneWidget);
    expect(find.textContaining('edited'), findsWidgets);
  });
}
