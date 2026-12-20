import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';

/// The ids of the rows being saved or deleted right now.
final busyIds = ValueNotifier<Set<String>>(const {});

/// Runs [work] with the row [id] marked busy until it ends.
Future<T> whileBusy<T>(String? id, Future<T> Function() work) async {
  if (id == null) return work();
  busyIds.value = {...busyIds.value, id};
  try {
    return await work();
  } finally {
    busyIds.value = {...busyIds.value}..remove(id);
  }
}

/// A row that fades and can't be tapped while its item is being saved. Its
/// three dots turn into a spinner (`AppRowMenu`).
class BusyArea extends StatelessWidget {
  const BusyArea({super.key, required this.id, required this.child});

  final String id;
  final Widget child;

  /// Whether the row around [context] is busy.
  static bool isBusyIn(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BusyScope>()?.isBusy ?? false;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: busyIds,
    builder: (context, ids, _) {
      final isBusy = ids.contains(id);
      return _BusyScope(
        isBusy: isBusy,
        child: AnimatedOpacity(
          opacity: isBusy ? 0.5 : 1,
          duration: const Duration(milliseconds: 200),
          child: IgnorePointer(ignoring: isBusy, child: child),
        ),
      );
    },
  );
}

class _BusyScope extends InheritedWidget {
  const _BusyScope({required this.isBusy, required super.child});

  final bool isBusy;

  @override
  bool updateShouldNotify(_BusyScope old) => isBusy != old.isBusy;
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
