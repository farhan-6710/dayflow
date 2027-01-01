import 'package:dayflow/theme/app_theme.dart';
import 'package:dayflow/widgets/toast/app_toast.dart';
import 'package:dayflow/widgets/toast/toast_host.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('of two toasts in the same moment, only the newest stays', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const SizedBox()),
    );
    final context = tester.element(find.byType(SizedBox).first);
    showAppToast(context, 'One');
    showAppToast(context, 'Two');
    await tester.pump();
    expect(find.byType(ToastHost), findsOneWidget);
    expect(find.text('Two'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(ToastHost), findsNothing);
  });

  testWidgets('a toast shows after the screen of the last one is gone', (
    tester,
  ) async {
    for (final message in ['One', 'Two']) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(message),
          theme: AppTheme.light,
          home: const SizedBox(),
        ),
      );
      showAppToast(tester.element(find.byType(SizedBox).first), message);
      await tester.pump();
      expect(find.text(message), findsOneWidget);
    }
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
