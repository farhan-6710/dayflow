import 'package:material_ui/material_ui.dart';

import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/widgets/app_toast.dart';

/// Runs one save, then toasts [done], or why it failed: the server's own
/// message, or [failed]. Every add, edit and delete goes through it. Returns
/// whether it worked.
Future<bool> saveWithToast(
  BuildContext context,
  Future<void> Function() save, {
  required String done,
  required String failed,
}) => _save(context, save, done, failed);

/// [saveWithToast] without a toast when it worked, for the chat.
Future<bool> saveQuietly(BuildContext context, Future<void> Function() save) =>
    _save(context, save, null, 'That did not work');

Future<bool> _save(
  BuildContext context,
  Future<void> Function() save,
  String? done,
  String failed,
) async {
  try {
    await save();
    if (done != null && context.mounted) showAppToast(context, done);
    return true;
  } catch (e) {
    debugPrint('$failed: $e');
    if (context.mounted) {
      showAppToast(
        context,
        e is ApiException ? e.message : '$failed. Try again.',
      );
    }
    return false;
  }
}
