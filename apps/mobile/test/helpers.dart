import 'package:dayflow/app/app.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/data/portal_store.dart';
import 'package:dayflow/data/theme_store.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_phone.dart';
import 'fake_server.dart';

/// Tests use a blocky default font, so load the real ones to measure real text widths.
Future<void> loadFonts() async {
  await (FontLoader(
    'Ovo',
  )..addFont(rootBundle.load('fonts/Ovo-Regular.ttf'))).load();
  await (FontLoader(
    'YoungSerif',
  )..addFont(rootBundle.load('fonts/YoungSerif-Regular.ttf'))).load();
}

/// Renders at [size] logical pixels until the test ends.
void useSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

/// Starts the app on an in-memory server (no network), signed out.
Future<void> startApp(WidgetTester tester, {FakeServer? server}) async {
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});
  api.client = (server ?? FakeServer()).client;
  await api.session.load();
  await portal.load();
  await theme.load();
  final data = AppData(alerts: FakeReminderAlerts(), openChat: fakeChat);
  await tester.pumpWidget(DayFlowApp(data: data));
  await tester.pumpAndSettle();
}

/// Starts the app and taps through sign in with the demo button.
Future<void> enterApp(WidgetTester tester, {FakeServer? server}) async {
  await startApp(tester, server: server);
  final demo = find.text('Continue with demo account');
  await scrollTo(tester, demo);
  await tester.tap(demo);
  await tester.pumpAndSettle();
}

/// Starts the app and signs in with the email and password of [server].
Future<void> signInTo(WidgetTester tester, FakeServer server) async {
  await startApp(tester, server: server);
  await fillSignIn(tester, server.email, server.password);
}

/// Fills the sign-in form and sends it.
Future<void> fillSignIn(
  WidgetTester tester,
  String email,
  String password,
) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), email);
  await tester.enterText(fields.at(1), password);
  await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await tester.pumpAndSettle();
}

/// Taps a bottom-bar tab by its label.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// Signs out from Profile.
Future<void> signOut(WidgetTester tester) async {
  await openTab(tester, 'Profile');
  await tester.tap(find.text('Sign out').hitTestable());
  await tester.pumpAndSettle();
}

/// Fills the open sheet's fields, in order, then taps Save.
Future<void> fillSheetAndSave(WidgetTester tester, List<String> values) async {
  for (final (index, value) in values.indexed) {
    final fields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(fields.at(index), value);
  }
  // Long forms scroll inside the sheet.
  await tester.ensureVisible(find.text('Save'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

/// Opens a row's menu and picks Edit or Delete.
Future<void> pickFromRowMenu(
  WidgetTester tester,
  String item,
  String action,
) async {
  // Rows sort by time, so scroll the row into view when it is off screen.
  if (find.byTooltip('Actions for $item').hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(find.byTooltip('Actions for $item'));
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byTooltip('Actions for $item').hitTestable());
  await tester.pumpAndSettle();
  await tester.tap(find.text(action).last);
  await tester.pumpAndSettle();
}

/// Picks Edit or Delete from a row's menu, and confirms the delete.
Future<void> rowAction(WidgetTester tester, String item, String action) async {
  await pickFromRowMenu(tester, item, action);
  if (action == 'Delete') {
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
  }
}

/// Scrolls the visible page until [finder] is on screen. Hidden tabs ignore
/// pointers, so the first hit-testable scrollable is the visible page's list.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).hitTestable().first,
  );
  // Not only its first pixel, at the edge of the screen
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}
