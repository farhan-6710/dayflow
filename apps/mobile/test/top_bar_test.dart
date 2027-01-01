import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/widgets/page/page_top_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// The fixed bar: no line on the banner, a line once it has scrolled away.
void main() {
  setUpAll(loadFonts);

  BoxDecoration barOf(WidgetTester tester) {
    final bar = find.descendant(
      of: find.byType(PageTopBar).hitTestable(),
      matching: find.byType(DecoratedBox),
    );
    return tester.widget<DecoratedBox>(bar.first).decoration as BoxDecoration;
  }

  Color lineOf(WidgetTester tester) =>
      (barOf(tester).border! as Border).bottom.color;

  testWidgets('the bar follows the banner and the page', (tester) async {
    useSize(tester, const Size(390, 700));
    await enterApp(tester);
    expect(lineOf(tester), AppColors.light.card);

    await tester.drag(find.text('To-do list'), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(lineOf(tester), AppColors.light.border);

    await tester.drag(find.text('To-do list'), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(lineOf(tester), AppColors.light.card);
  });

  testWidgets('the scrolled bar is dark in the dark theme', (tester) async {
    useSize(tester, const Size(390, 844));
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await enterApp(tester);
    expect(barOf(tester).color, AppColors.dark.card);
    await tester.drag(find.text('To-do list'), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(lineOf(tester), AppColors.dark.border);
  });

  testWidgets('a page shows its title in the bar once the banner is gone', (
    tester,
  ) async {
    useSize(tester, const Size(390, 600));
    await enterApp(tester);
    await openTab(tester, 'Profile');
    await scrollTo(tester, find.text('Settings'));
    await tester.tap(find.text('Settings').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Settings').hitTestable(), findsOneWidget);
    await tester.drag(find.text('Appearance'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(PageTopBar),
        matching: find.text('Settings'),
      ),
      findsOneWidget,
    );
  });
}
