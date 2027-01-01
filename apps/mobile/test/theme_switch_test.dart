import 'package:dayflow/widgets/page/page_top_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_server.dart';
import 'helpers.dart';

/// A page that was not on screen during a theme change shows the new theme
/// from its first frame.
void main() {
  setUpAll(loadFonts);

  /// The red of each page's top bar: 244 light, 26 dark.
  List<int> barReds() => [
    for (final bar in find.byType(PageTopBar).evaluate())
      (((find
                                  .descendant(
                                    of: find.byWidget(bar.widget),
                                    matching: find.byType(DecoratedBox),
                                  )
                                  .evaluate()
                                  .first
                                  .widget
                              as DecoratedBox)
                          .decoration
                      as BoxDecoration)
                  .color!
                  .r *
              255)
          .round(),
  ];

  testWidgets('every page is dark at once after dark mode is turned on', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    // Without the fade, a page shows its first frame in full
    final server = FakeServer()..settings['page_transitions'] = false;
    await enterApp(tester, server: server);
    await tester.tap(find.byTooltip('Open menu').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close menu').hitTestable().first);
    await tester.pumpAndSettle();
    expect(barReds(), everyElement(26));

    await tester.tap(find.text('My Calendar').last);
    await tester.pump();
    expect(barReds(), everyElement(26));
  });
}
