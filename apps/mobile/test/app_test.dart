import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/auth/sign_in_screen.dart';
import 'package:dayflow/theme/app_theme.dart';

import 'fake_services.dart';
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
      for (final tab in ['Tasks', 'Projects', 'Clients', 'More', 'Home']) {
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
          AppDataScope(
            data: AppData(services: FakeServices(FakeServer())),
            child: MaterialApp(theme: theme, home: const SignInScreen()),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('the drawer reaches Daily Reminders', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await tester.tap(find.byTooltip('Open menu').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily Reminders').last);
    await tester.pumpAndSettle();
    expect(find.text('Morning Workout').hitTestable(), findsOneWidget);
  });

  testWidgets('the More screen switches to dark', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'More');
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    final context = tester.element(find.text('Theme'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('large text doesn\'t break the main screens', (tester) async {
    useSize(tester, const Size(390, 844));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await enterApp(tester);
    for (final tab in ['Tasks', 'Projects', 'Clients', 'More']) {
      await openTab(tester, tab);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('sign out returns to sign in', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await tester.tap(find.byTooltip('Open menu').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Continue with demo account'), findsOneWidget);
  });
}
