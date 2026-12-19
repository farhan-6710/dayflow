import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/widgets/page_top_bar.dart';

import 'helpers.dart';

/// The fixed bar: charcoal on the banner, then the page's colour and a line.
void main() {
  setUpAll(loadFonts);

  BoxDecoration barOf(WidgetTester tester) {
    final bar = find.descendant(
      of: find.byType(PageTopBar).hitTestable(),
      matching: find.byType(AnimatedContainer),
    );
    return tester.widget<AnimatedContainer>(bar.first).decoration!
        as BoxDecoration;
  }

  testWidgets('the bar follows the banner and the page', (tester) async {
    useSize(tester, const Size(390, 700));
    await enterApp(tester);
    expect(barOf(tester).color, AppColors.banner);

    await tester.drag(find.text('To-do list'), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(barOf(tester).color, AppColors.light.background);
    expect(
      (barOf(tester).border! as Border).bottom.color,
      AppColors.light.border,
    );

    await tester.drag(find.text('To-do list'), const Offset(0, 600));
    await tester.pumpAndSettle();
    expect(barOf(tester).color, AppColors.banner);
  });

  testWidgets('a page shows its title in the bar once the banner is gone', (
    tester,
  ) async {
    useSize(tester, const Size(390, 600));
    await enterApp(tester);
    await openTab(tester, 'Profile');
    await tester.tap(find.text('Settings').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Settings').hitTestable(), findsOneWidget);
    await tester.drag(find.text('Email'), const Offset(0, -300));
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
