import 'package:dayflow/features/client_activities/meeting_end_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// The server gets a Google Meet link for an online meeting, which takes a
/// while. The form says so, then the meeting can be joined.
void main() {
  setUpAll(loadFonts);

  testWidgets('an online meeting waits for its Meet link', (tester) async {
    useSize(tester, const Size(390, 844));
    final server = FakeServer();
    await enterApp(tester, server: server);
    await openTab(tester, 'Projects');
    await tester.tap(find.text('Eat Rite site upkeep').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Activities').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Meetings'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('New meeting').hitTestable());
    await tester.pumpAndSettle();
    server.delay = const Duration(seconds: 1);
    await tester.enterText(find.byType(TextFormField).first, 'Weekly check-in');
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text(meetLinkWait), findsOneWidget);
    await tester.pumpAndSettle();
    expect(
      server.requests.lastWhere((r) => r.startsWith('POST /activities/meet')),
      contains('"venue":"online"'),
    );
    expect(find.text('Weekly check-in'), findsWidgets);
    expect(find.text('Join'), findsNWidgets(2));
  });
}
