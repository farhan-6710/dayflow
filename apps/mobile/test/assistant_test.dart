import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/features/assistant/assistant_links.dart';
import 'package:dayflow/features/assistant/assistant_screen.dart';
import 'package:dayflow/features/assistant/tools/assistant_tools.dart';
import 'package:dayflow/features/projects/project_detail_screen.dart';
import 'package:dayflow/services/api_answer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// Flowy: a question, the tools it asks for, the answer typing out, and links.
void main() {
  setUpAll(loadFonts);

  // The status dot keeps pulsing, so the screen never settles
  Future<void> wait(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  Future<FakeServer> openFlowy(WidgetTester tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await tester.tap(find.byTooltip('Ask Flowy').hitTestable());
    await wait(tester);
    return server;
  }

  testWidgets('a suggestion runs a tool, and the answer types out', (
    tester,
  ) async {
    final server = await openFlowy(tester);
    expect(find.text('Demo!'), findsOneWidget);

    await tester.tap(find.text('Show my pending tasks'));
    await wait(tester);
    final asks = server.requests.where((r) => r.startsWith('POST /assistant'));
    expect(asks, hasLength(2));
    expect(asks.last, contains('"functionResponse"'));
    expect(asks.last, contains('"name":"get_tasks"'));
    expect(find.textContaining('open tasks'), findsOneWidget);
    expect(find.textContaining('Send invoice to Eat Rite'), findsOneWidget);

    // The link leaves the chat for My Calendar
    await tester.tapOnText(find.textRange.ofSubstring('the calendar'));
    await wait(tester);
    expect(find.byType(AssistantScreen), findsNothing);
    expect(find.text('Today').hitTestable(), findsOneWidget);
  });

  testWidgets('without an API key, the answer leads to Settings', (
    tester,
  ) async {
    await openFlowy(tester);
    await tester.enterText(find.byType(TextField), 'is there a key?');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await wait(tester);
    expect(find.textContaining('add your Gemini API key'), findsOneWidget);
    await tester.tapOnText(find.textRange.ofSubstring('Settings'));
    await wait(tester);
    await tester.scrollUntilVisible(
      find.text('Save key'),
      200,
      scrollable: find.byType(Scrollable).hitTestable().first,
    );
    expect(find.text('Flowy, your assistant'), findsOneWidget);
  });

  testWidgets('a web address opens the same page of the app', (tester) async {
    const tabs = {
      '/workspace/dashboard': AppTab.home,
      '/workspace/my-calendar?date=2026-01-31': AppTab.calendar,
      '/workspace/projects-management': AppTab.projects,
      '/workspace/reminders': AppTab.reminders,
      '/workspace/account': AppTab.profile,
    };
    await openFlowy(tester);
    for (final MapEntry(key: link, value: tab) in tabs.entries) {
      AppTab? opened;
      final chat = tester.element(find.byType(AssistantScreen));
      await openAssistantLink(chat, link, (tab) => opened = tab);
      await wait(tester);
      expect(opened, tab);
      expect(find.byType(AssistantScreen), findsNothing);
      await tester.tap(find.byTooltip('Ask Flowy').hitTestable());
      await wait(tester);
    }

    // A link to one project opens that project, not the list
    final chat = tester.element(find.byType(AssistantScreen));
    const project = '/workspace/projects-management/p1/notes/n1';
    await openAssistantLink(chat, project, (_) => fail('Opened a tab'));
    await wait(tester);
    expect(find.byType(ProjectDetailScreen), findsOneWidget);
  });

  testWidgets('the keyboard sends, an error offers Try again', (tester) async {
    final server = await openFlowy(tester);
    await tester.enterText(find.byType(TextField), 'please fail');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await wait(tester);
    expect(find.text('please fail'), findsOneWidget);
    expect(find.text('Flowy is resting.'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await wait(tester);
    final asks = server.requests.where((r) => r.startsWith('POST /assistant'));
    expect(asks, hasLength(2));
    // One question on screen, asked twice
    expect(find.text('please fail'), findsOneWidget);
  });

  testWidgets('the chat stays when closed, until New chat', (tester) async {
    await openFlowy(tester);
    await tester.enterText(find.byType(TextField), 'hi');
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await wait(tester);
    expect(find.textContaining('How can I help?'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await wait(tester);
    await tester.tap(find.byTooltip('Ask Flowy').hitTestable());
    await wait(tester);
    expect(find.textContaining('How can I help?'), findsOneWidget);

    await tester.tap(find.byTooltip('Start a new chat'));
    await wait(tester);
    expect(find.text('Show my pending tasks'), findsOneWidget);
  });

  testWidgets('the reminders tool answers with when each one rings', (
    tester,
  ) async {
    await enterApp(tester);
    final answer = (await tester.runAsync(
      () => runAssistantTool('get_reminders', const {}),
    ))!;
    final reminders = (answer['reminders'] as List).cast<Json>();
    expect(answer['total'], 4);
    expect(reminders.first['when'], startsWith('Next: '));
    expect(answer['link'], '/workspace/reminders');
  });
}
