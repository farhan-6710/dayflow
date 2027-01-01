import 'package:dayflow/data/session_store.dart';
import 'package:dayflow/features/settings/settings_screen.dart';
import 'package:dayflow/services/api_answer.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Signs in [userId] directly, as a link to the app does.
Future<void> _signIn(WidgetTester tester, String userId) async {
  final session = api.session.value!.toJson();
  await api.session.save(
    Session.fromJson({
      ...session,
      'user': {...session['user'] as Json, 'id': userId},
    }),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFonts);

  testWidgets('open pages close when another person signs in, not when the '
      'login is renewed', (tester) async {
    useSize(tester, const Size(390, 844));
    await enterApp(tester);
    await openTab(tester, 'Profile');
    await tester.tap(find.text('Settings').hitTestable());
    await tester.pumpAndSettle();

    await _signIn(tester, api.session.value!.userId);
    expect(find.byType(SettingsScreen), findsOneWidget);

    await _signIn(tester, 'u2');
    expect(find.byType(SettingsScreen), findsNothing);
  });
}
