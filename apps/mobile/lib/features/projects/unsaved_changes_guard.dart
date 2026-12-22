import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// Asks "Discard changes?" before leaving a page with unsaved edits, by the
/// back arrow or the system back gesture, like the web's unsaved-changes guard.
class UnsavedChangesGuard extends StatelessWidget {
  const UnsavedChangesGuard({
    super.key,
    required this.hasUnsavedChanges,
    required this.child,
  });

  final bool hasUnsavedChanges;
  final Widget child;

  Future<void> _confirmLeave(BuildContext context) async {
    final discard = await showAppConfirmDialog(
      context,
      title: 'Discard changes?',
      message: 'Your edits have not been saved.',
      confirmLabel: 'Discard',
    );
    if (discard && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave(context);
      },
      child: child,
    );
  }
}
