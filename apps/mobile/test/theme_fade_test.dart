import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/app/nav_item.dart';
import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The buttons and two tabs of the bottom bar.
Widget _app({ThemeMode mode = ThemeMode.light, AppTab chosen = AppTab.home}) =>
    MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      home: Scaffold(
        body: Column(
          children: [
            TextButton(onPressed: () {}, child: const Text('Text')),
            OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
            FilledButton(onPressed: () {}, child: const Text('Filled')),
            IconButton(onPressed: () {}, icon: const Icon(Icons.add)),
            for (final tab in [AppTab.home, AppTab.profile])
              NavItem(tab: tab, selected: tab == chosen, onTap: () {}),
          ],
        ),
      ),
    );

/// The colour of every text and icon, and of what is behind it.
List<Color?> _colours(WidgetTester tester) => [
  for (final text in tester.widgetList<RichText>(find.byType(RichText)))
    text.text.style?.color,
  for (final part in tester.widgetList<Material>(find.byType(Material)))
    part.color,
];

Color? _nameColour(WidgetTester tester, AppTab tab) =>
    tester.widget<Text>(find.text(tab.label)).style?.color;

void main() {
  testWidgets('buttons and tabs finish a theme switch together with the page', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpWidget(_app(mode: ThemeMode.dark));
    await tester.pump(kThemeAnimationDuration);
    final page = tester.element(find.byType(Column).first);
    expect(Theme.of(page).scaffoldBackgroundColor, AppColors.dark.background);

    final colours = _colours(tester);
    await tester.pumpAndSettle();
    expect(colours, _colours(tester));
  });

  testWidgets('the name of a tab fades when another tab is chosen', (
    tester,
  ) async {
    const from = AppColors.light;
    await tester.pumpWidget(_app());
    await tester.pumpWidget(_app(chosen: AppTab.profile));
    expect(_nameColour(tester, AppTab.profile), from.mutedForeground);
    await tester.pump(const Duration(milliseconds: 125));
    expect(
      _nameColour(tester, AppTab.profile),
      Color.lerp(from.mutedForeground, from.background, 0.5),
    );
    await tester.pump(const Duration(milliseconds: 125));
    expect(_nameColour(tester, AppTab.profile), from.background);
    expect(_nameColour(tester, AppTab.home), from.mutedForeground);
  });
}
