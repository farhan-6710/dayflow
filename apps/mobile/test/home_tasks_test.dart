import 'package:dayflow/features/assistant/tools/assistant_tools.dart';
import 'package:dayflow/services/api_answer.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// The app asks for a few tasks, and the server counts the rest.
void main() {
  setUpAll(loadFonts);

  String dayFromNow(int days) =>
      DateFormatters.isoDate(DateUtils.addDaysToDate(DateTime.now(), days));

  /// Six open tasks from before today, and one completed.
  FakeServer lateServer() {
    final server = FakeServer()..clear();
    for (var i = 1; i <= 7; i++) {
      server.addTask({
        'title': 'Late $i',
        'status': i == 7 ? 'done' : 'todo',
        'priority': 'medium',
        'due_date': dayFromNow(-i),
      });
    }
    return server;
  }

  testWidgets('a tab shows four tasks, counts all and links to My Calendar', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    final server = lateServer();
    await enterApp(tester, server: server);
    await scrollTo(tester, find.text('Overdue (6)'));
    await tester.tap(find.text('Overdue (6)'));
    await tester.pumpAndSettle();
    expect(find.text('Late 4'), findsOneWidget);
    expect(find.text('Late 5'), findsNothing);
    expect(server.addresses, isNot(contains('GET /tasks?')));

    final link = find.text('To see all 6 tasks, visit My Calendar');
    await scrollTo(tester, link);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.text('Overdue (6)').hitTestable(), findsNothing);
    expect(find.bySemanticsLabel('Add task').hitTestable(), findsOneWidget);
  });

  testWidgets('the schedule tool counts the open tasks due before the day', (
    tester,
  ) async {
    await enterApp(tester, server: lateServer());
    Future<Json> schedule(int day) async => (await tester.runAsync(
      () => runAssistantTool('get_schedule', {'date': dayFromNow(day)}),
    ))!;
    final today = await schedule(0);
    expect(today['overdue_open_tasks'], 6);
    expect(today['tasks_due'], isEmpty);
    final earlier = await schedule(-3);
    expect(earlier['overdue_open_tasks'], 3);
    expect((earlier['tasks_due'] as List).single['title'], 'Late 3');
  });

  testWidgets('a task changed on a project also changes on Home', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await openTab(tester, 'Projects');
    await tester.tap(find.text('Eat Rite site upkeep').hitTestable().first);
    await tester.pumpAndSettle();
    await scrollTo(tester, find.text('Reply to client emails'));
    await rowAction(tester, 'Reply to client emails', 'Delete');
    expect(find.text('Reply to client emails'), findsNothing);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    await openTab(tester, 'Home');
    expect(find.text('Reply to client emails'), findsNothing);
  });
}
