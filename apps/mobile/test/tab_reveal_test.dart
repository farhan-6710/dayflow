import 'package:dayflow/widgets/tabs/tab_fade_in.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  double shown(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find.descendant(
          of: find.byType(TabFadeIn),
          matching: find.byType(FadeTransition),
        ),
      )
      .opacity
      .value;

  testWidgets('the content comes in when the tab changes, and keeps its text', (
    tester,
  ) async {
    Widget page(int tab) => MaterialApp(
      home: Material(
        child: TabFadeIn(tab: tab, child: const TextField()),
      ),
    );
    await tester.pumpWidget(page(0));
    expect(shown(tester), 1);
    await tester.enterText(find.byType(TextField), 'draft');

    await tester.pumpWidget(page(1));
    expect(shown(tester), 0);
    await tester.pump(const Duration(milliseconds: 60));
    expect(shown(tester), inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 340));
    expect(shown(tester), 1);
    expect(find.text('draft'), findsOneWidget);
  });

  testWidgets('a main page comes in when it opens, not when it closes', (
    tester,
  ) async {
    Widget page({required bool isActive}) => MaterialApp(
      home: ActivePage(
        isActive: isActive,
        child: const TabFadeIn(child: Text('Projects')),
      ),
    );
    await tester.pumpWidget(page(isActive: true));
    await tester.pumpWidget(page(isActive: false));
    expect(shown(tester), 1);
    await tester.pumpWidget(page(isActive: true));
    expect(shown(tester), 0);
    await tester.pumpAndSettle();
    expect(shown(tester), 1);
  });
}
