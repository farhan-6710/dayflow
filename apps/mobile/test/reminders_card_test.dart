import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/dashboard/reminders_card.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/theme/app_theme.dart';

import 'helpers.dart';

/// The Reminders card on Home is only empty when there are no reminders.
void main() {
  setUpAll(loadFonts);

  Future<void> show(WidgetTester tester, List<Reminder> reminders) async {
    useSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: RemindersCard(reminders: reminders, onOpenAll: () {}),
        ),
      ),
    );
  }

  testWidgets('a reminder that will not ring is listed, with why', (
    tester,
  ) async {
    await show(tester, [
      Reminder(
        id: 'r',
        title: 'Testing Reminders',
        description: '',
        time: '10:15 AM',
        days: List.filled(7, false),
      ),
    ]);
    expect(find.text('Testing Reminders'), findsOneWidget);
    expect(find.text('No repeat days chosen'), findsOneWidget);
    expect(find.text('None is coming up'), findsOneWidget);
    expect(find.textContaining('Add'), findsNothing);
  });

  testWidgets('no reminders at all shows where to add the first', (
    tester,
  ) async {
    await show(tester, const []);
    expect(find.text('Add your first reminder'), findsOneWidget);
  });
}
