import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dayflow/services/theme_store.dart';

import 'helpers.dart';

/// The theme choice, kept on the phone.
void main() {
  setUpAll(loadFonts);

  testWidgets('a choice in Settings stays after the app is closed', (
    tester,
  ) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'Profile');
    await tester.tap(find.text('Settings').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Dark theme'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Theme'))).brightness,
      Brightness.dark,
    );
    expect(find.text('Always dark.'), findsOneWidget);

    // A fresh start reads it back from the phone
    final saved = (await SharedPreferences.getInstance()).getString('theme');
    expect(saved, 'dark');
    theme.choice = ThemeChoice.system;
    await theme.load();
    expect(theme.choice, ThemeChoice.dark);
    expect(theme.value, ThemeMode.dark);
  });

  testWidgets('the old Auto choice opens as System', (tester) async {
    SharedPreferences.setMockInitialValues({'theme': 'auto'});
    await theme.load();
    expect(theme.choice, ThemeChoice.system);
    expect(theme.value, ThemeMode.system);
  });
}
