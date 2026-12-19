import 'package:material_ui/material_ui.dart';

import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// Runs one save, then toasts [done], or why it failed. Returns whether it
/// worked.
Future<bool> saveWithToast(
  BuildContext context,
  Future<void> Function() save, {
  String? done,
}) async {
  // Read first: a deleted row is gone from the screen before its toast
  final messenger = ScaffoldMessenger.of(context);
  final palette = context.palette;
  try {
    await save();
    if (done != null) showToastIn(messenger, palette, done);
    return true;
  } catch (e) {
    debugPrint('Saving failed: $e');
    showToastIn(messenger, palette, errorMessage(e));
    return false;
  }
}
