import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/dashboard/day_dial.dart';
import 'package:dayflow/features/dashboard/up_next_stack.dart';
import 'package:dayflow/theme/app_theme.dart';

import 'helpers.dart';

void main() {
  testWidgets('tapping the dial turns the text in its middle', (tester) async {
    await enterApp(tester);
    for (final label in ['left today', 'of today', 'to come', 'left today']) {
      expect(find.text(label), findsOneWidget);
      await tester.tap(find.byType(DayDial));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a tap or a far swipe brings the next card forward', (
    tester,
  ) async {
    useSize(tester, const Size(390, 300));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: UpNextStack(
          now: DateTime(2026, 12, 9, 13),
          items: [
            for (final (title, hour) in [('A', 14), ('B', 15), ('C', 16)])
              (
                title: title,
                time: '${hour - 12}:00 PM',
                minutes: hour * 60,
                isReminder: true,
              ),
          ],
        ),
      ),
    );
    final stack = find.byType(UpNextStack);
    // Only the front card is there for screen readers
    void expectFront(String title) =>
        expect(tester.getSemantics(stack).label, contains('\n$title\n'));

    expectFront('A');
    await tester.tap(stack);
    await tester.pumpAndSettle();
    expectFront('B');
    await tester.drag(stack, const Offset(60, 0));
    await tester.pumpAndSettle();
    expectFront('B');
    await tester.drag(stack, const Offset(200, 0));
    await tester.pumpAndSettle();
    expectFront('C');
    await tester.tap(stack);
    await tester.pumpAndSettle();
    expectFront('A');
  });
}
