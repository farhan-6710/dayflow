import 'package:flutter/foundation.dart';

import 'package:dayflow/models/has_id.dart';

/// One in-memory list that tells its listeners when it changes.
/// Every change replaces the list, so a list a widget holds never changes under it.
class ListStore<T extends HasId> extends ValueNotifier<List<T>> {
  ListStore(List<T> initial) : super(List.unmodifiable(initial));

  static int _counter = 0;

  /// A new unique id for an item created in the app.
  static String newId() =>
      'new-${DateTime.now().microsecondsSinceEpoch}-${_counter++}';

  /// The item with [id], or null once it has been deleted.
  T? byId(String id) {
    for (final item in value) {
      if (item.id == id) return item;
    }
    return null;
  }

  void add(T item) => value = List.unmodifiable([...value, item]);

  /// Replaces the item with the same id.
  void update(T item) => value = List.unmodifiable([
    for (final existing in value) existing.id == item.id ? item : existing,
  ]);

  void remove(String id) =>
      value = List.unmodifiable(value.where((item) => item.id != id));

  /// Removes every item [test] matches, such as a deleted project's links.
  void removeWhere(bool Function(T item) test) =>
      value = List.unmodifiable(value.where((item) => !test(item)));

  /// Moves the item at [oldIndex] so it ends up at [newIndex].
  void move(int oldIndex, int newIndex) {
    final items = [...value];
    items.insert(newIndex, items.removeAt(oldIndex));
    value = List.unmodifiable(items);
  }
}
