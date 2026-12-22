import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayflow/features/auth/sign_in_screen.dart';
import 'package:dayflow/theme/app_theme.dart';

import 'helpers.dart';

/// Small, medium and large phones, and a tablet. Any layout overflow fails these tests.
const _sizes = {
  'small phone': Size(310, 640),
  'phone': Size(390, 844),
  'large phone': Size(430, 932),
  'tablet': Size(768, 1024),
};

void main() {
  setUpAll(loadFonts);

  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    testWidgets('every tab renders on a $name', (tester) async {
      useSize(tester, size);
      await enterApp(tester);
      for (final tab in [
        'My Calendar',
        'Projects',
        'Reminders',
        'Profile',
        'Home',
      ]) {
        await openTab(tester, tab);
        expect(tester.takeException(), isNull);
      }
    });

    for (final (themeName, theme) in [
      ('light', AppTheme.light),
      ('dark', AppTheme.dark),
    ]) {
      testWidgets('sign in renders in $themeName on a $name', (tester) async {
        useSize(tester, size);
        await tester.pumpWidget(
          MaterialApp(theme: theme, home: const SignInScreen()),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('large text doesn\'t break the main screens', (tester) async {
    useSize(tester, const Size(390, 844));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await enterApp(tester);
    for (final tab in ['My Calendar', 'Projects', 'Reminders', 'Profile']) {
      await openTab(tester, tab);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('sign out returns to sign in', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await signOut(tester);
    expect(find.text('Continue with demo account'), findsOneWidget);
  });
}
