import 'package:material_ui/material_ui.dart';

import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/widgets/app_toast.dart';
import 'package:dayflow/widgets/busy_area.dart';

/// Runs one save, then toasts [done], or why it failed. Returns whether it
/// worked. With [busy] a toast with a spinner says what is going on until
/// then, with [item] under it. The row [busyId] fades meanwhile.
Future<bool> saveWithToast(
  BuildContext context,
  Future<void> Function() save, {
  String? done,
  String? busy,
  String? item,
  String? busyId,
}) async {
  // Read first: a deleted row is gone from the screen before its toast
  final overlay = Overlay.of(context, rootOverlay: true);
  final toast = busy == null
      ? null
      : showLoadingToast(context, busy, description: item);
  try {
    await whileBusy(busyId, save);
    if (toast != null) {
      toast.done(done ?? 'Saved');
    } else if (done != null) {
      toastOn(overlay, (kind: ToastKind.done, title: done, description: null));
    }
    return true;
  } catch (e) {
    debugPrint('Saving failed: $e');
    if (toast != null) {
      toast.failed(errorMessage(e));
      return false;
    }
    toastOn(overlay, (
      kind: ToastKind.failed,
      title: 'Something went wrong',
      description: errorMessage(e),
    ));
    return false;
  }
}
