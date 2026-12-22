import 'package:dayflow/theme/app_palette.dart';
import 'package:material_ui/material_ui.dart';

/// The ids of the rows being saved or deleted right now.
final savingRowIds = ValueNotifier<Set<String>>(const {});

/// Runs [work] with the row [id] shown as saving until it ends.
Future<T> showRowSaving<T>(String? id, Future<T> Function() work) async {
  if (id == null) return work();
  savingRowIds.value = {...savingRowIds.value, id};
  try {
    return await work();
  } finally {
    savingRowIds.value = {...savingRowIds.value}..remove(id);
  }
}

/// A row that fades and can't be tapped while its item is being saved. Its
/// three dots turn into a spinner (`AppRowMenu`).
class SavingRow extends StatelessWidget {
  const SavingRow({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  /// Whether the row around [context] is saving.
  static bool isSavingIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SavingScope>()?.isSaving ??
      false;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: savingRowIds,
    builder: (context, ids, _) {
      final isSaving = ids.contains(id);
      return _SavingScope(
        isSaving: isSaving,
        child: AnimatedOpacity(
          opacity: isSaving ? 0.5 : 1,
          duration: const Duration(milliseconds: 200),
          child: IgnorePointer(ignoring: isSaving, child: child),
        ),
      );
    },
  );
}

class _SavingScope extends InheritedWidget {
  const _SavingScope({required this.isSaving, required super.child});

  final bool isSaving;

  @override
  bool updateShouldNotify(_SavingScope old) => isSaving != old.isSaving;
}

/// In place of a row's actions while it saves.
class RowSpinner extends StatelessWidget {
  const RowSpinner({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Saving',
    child: SizedBox.square(
      dimension: 48,
      child: Center(
        child: SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: context.palette.mutedForeground,
          ),
        ),
      ),
    ),
  );
}
