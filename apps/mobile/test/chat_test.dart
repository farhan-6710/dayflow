import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/client_activities/chat_message_bubble.dart';

import 'helpers.dart';

/// The chat with a client, and the private notes about one.
void main() {
  setUpAll(loadFonts);

  Future<void> openMessageMenu(WidgetTester tester, String message) async {
    final menu = find.descendant(
      of: find.ancestor(
        of: find.text(message),
        matching: find.byType(ChatMessageBubble),
      ),
      matching: find.byTooltip('Message actions'),
    );
    await tester.ensureVisible(menu);
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
  }

  testWidgets('the chat sends, edits, reacts and deletes', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'Projects');
    await tester.tap(find.text('Eat Rite site upkeep').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activities').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    const theirs = 'Can we see the gift card page today?';
    expect(find.text(theirs), findsOneWidget);
    expect(find.text('🎉'), findsOneWidget);

    await scrollTo(tester, find.byTooltip('Send'));
    await tester.enterText(find.byType(TextField).last, 'Sending it now');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Sending it now'), findsOneWidget);

    await openMessageMenu(tester, 'Sending it now');
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Sent it');
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Sent it'), findsOneWidget);
    expect(find.textContaining('Edited'), findsOneWidget);

    // Someone else's message can be reacted to, not changed.
    await openMessageMenu(tester, theirs);
    expect(find.text('Edit'), findsNothing);
    await tester.tap(find.byTooltip('React 👍'));
    await tester.pumpAndSettle();
    expect(find.text('👍'), findsOneWidget);

    await openMessageMenu(tester, 'Sent it');
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Sent it'), findsNothing);
  });

  testWidgets('private notes about a client are added and edited', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'Clients');
    await tester.tap(find.text('Eat Rite').hitTestable());
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Private notes'));
    await tester.tap(find.text('Private notes'));
    await tester.pumpAndSettle();

    await scrollTo(tester, find.byTooltip('Send'));
    await tester.enterText(find.byType(TextField).last, 'Invoice sent today');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Note saved'), findsOneWidget);
    expect(find.text('Invoice sent today'), findsOneWidget);

    await tester.tap(find.byTooltip('Actions for this note').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Invoice paid');
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Invoice paid'), findsOneWidget);
  });
}
