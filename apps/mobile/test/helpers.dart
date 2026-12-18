import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dayflow/app/app.dart';

import 'fake_services.dart';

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
  final services = FakeServices(server ?? FakeServer());
  await tester.pumpWidget(DayFlowApp(services: services));
  await tester.pumpAndSettle();
}

/// Starts the app and taps through sign in with the demo button.
Future<void> enterApp(WidgetTester tester, {FakeServer? server}) async {
  await startApp(tester, server: server);
  final demo = find.text('Continue with demo account');
  await tester.ensureVisible(demo);
  await tester.pumpAndSettle();
  await tester.tap(demo);
  await tester.pumpAndSettle();
}

/// Taps a bottom-bar tab by its label.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// Fills the open sheet's fields, in order, then taps Save.
Future<void> fillSheetAndSave(WidgetTester tester, List<String> values) async {
  for (final (index, value) in values.indexed) {
    await tester.enterText(find.byType(TextFormField).at(index), value);
  }
  // Long forms scroll inside the sheet.
  await tester.ensureVisible(find.text('Save'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

/// Opens a row's menu and picks Edit or Delete (confirming the delete).
Future<void> rowAction(WidgetTester tester, String item, String action) async {
  await tester.tap(find.byTooltip('Actions for $item').hitTestable());
  await tester.pumpAndSettle();
  await tester.tap(find.text(action).last);
  await tester.pumpAndSettle();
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
  await tester.pumpAndSettle();
}
