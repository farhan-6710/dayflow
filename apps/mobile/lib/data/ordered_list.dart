import 'package:dayflow/data/server_list.dart';
import 'package:dayflow/models/has_id.dart';

/// A [ServerList] the user can put in order: todos and notes.
class OrderedList<T extends HasId> extends ServerList<T> {
  OrderedList(
    super.service, {
    required super.name,
    required super.fetchAll,
    required this.reorder,
  }) : super(newFirst: true);

  /// Saves the order of these ids.
  final Future<void> Function(List<String> ids) reorder;

  /// Moves an item at once, then saves the order of the items [belongs]
  /// matches. If that fails it loads the saved order again and throws.
  Future<void> moveAndSave(
    int oldIndex,
    int newIndex, {
    bool Function(T item)? belongs,
  }) async {
    move(oldIndex, newIndex);
    final moved = belongs == null ? value : value.where(belongs);
    try {
      await reorder([for (final item in moved) item.id]);
    } catch (_) {
      await load();
      rethrow;
    }
  }
}
