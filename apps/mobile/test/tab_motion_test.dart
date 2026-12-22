import 'package:dayflow/app/app_bottom_nav.dart';
import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/theme/app_theme.dart';
import 'package:dayflow/widgets/tabs/underline_tabs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [build] with the value it last selected.
Widget _app<T>(
  T first,
  Widget Function(T value, ValueChanged<T> select) build,
) {
  var value = first;
  return MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: Align(
        alignment: Alignment.bottomCenter,
        child: StatefulBuilder(
          builder: (context, setState) =>
              build(value, (next) => setState(() => value = next)),
        ),
      ),
    ),
  );
}

/// Taps [label] and checks that [mark] is on its way, then there after 250 ms.
Future<void> _expectSlide(
  WidgetTester tester,
  Finder mark,
  String label,
) async {
  final from = tester.getCenter(mark).dx;
  final to = tester.getCenter(find.text(label)).dx;
  await tester.tap(find.text(label));
  await tester.pump();
  expect(tester.getCenter(mark).dx, moreOrLessEquals(from, epsilon: 1));
  await tester.pump(const Duration(milliseconds: 40));
  expect(tester.getCenter(mark).dx, greaterThan(from + 1));
  expect(tester.getCenter(mark).dx, lessThan(to - 1));
  await tester.pump(const Duration(milliseconds: 210));
  expect(tester.getCenter(mark).dx, moreOrLessEquals(to, epsilon: 1));
}

void main() {
  testWidgets('the line slides to the new tab', (tester) async {
    await tester.pumpWidget(
      _app(
        0,
        (value, select) => UnderlineTabs(
          labels: const ['All', 'Active (15)', 'Inactive (2)'],
          selected: value,
          onSelect: select,
        ),
      ),
    );
    final line = find.descendant(
      of: find.byType(AnimatedPositioned),
      matching: find.byType(DecoratedBox),
    );
    await _expectSlide(tester, line, 'Inactive (2)');
  });

  testWidgets('the tile of the bottom bar slides to the new page', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        AppTab.home,
        (value, select) => AppBottomNav(current: value, onSelect: select),
      ),
    );
    final tile = find.descendant(
      of: find.byType(AnimatedAlign),
      matching: find.byType(Container),
    );
    await _expectSlide(tester, tile, AppTab.reminders.label);
  });
}
