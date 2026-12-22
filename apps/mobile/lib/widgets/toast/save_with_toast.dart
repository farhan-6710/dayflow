import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/widgets/busy_area.dart';
import 'package:dayflow/widgets/toast/app_toast.dart';
import 'package:material_ui/material_ui.dart';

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
      Toast.show(overlay, (
        kind: ToastKind.done,
        title: done,
        description: null,
      ));
    }
    return true;
  } catch (e) {
    debugPrint('Saving failed: $e');
    final why = errorMessage(e);
    if (toast != null) {
      toast.failed(why);
    } else {
      Toast.show(overlay, (
        kind: ToastKind.failed,
        title: 'Something went wrong',
        description: why,
      ));
    }
    return false;
  }
}
