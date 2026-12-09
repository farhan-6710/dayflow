import 'package:material_ui/material_ui.dart';

import 'package:dayflow/widgets/app_toast.dart';

/// Runs one save to Supabase, then toasts [done], or [failed] if it threw
/// (the error is logged). Every add, edit and delete goes through it.
Future<void> saveWithToast(
  BuildContext context,
  Future<void> Function() save, {
  required String done,
  required String failed,
}) async {
  try {
    await save();
    if (context.mounted) showAppToast(context, done);
  } catch (e) {
    debugPrint('$failed: $e');
    if (context.mounted) showAppToast(context, '$failed. Try again.');
  }
}
