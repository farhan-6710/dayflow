import 'package:flutter/foundation.dart';

import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/todo.dart';
import 'package:dayflow/services/todo_service.dart';

/// The signed-in user's dashboard todos, from Supabase, in their saved order.
class TodoData {
  TodoData(this._service);

  final TodoService _service;

  final items = ListStore<Todo>(const []);
  final loading = ValueNotifier(false);

  /// Why the last load failed, or null.
  final error = ValueNotifier<String?>(null);

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      items.value = List.unmodifiable(await _service.fetchAll());
    } catch (e) {
      debugPrint('Loading todos failed: $e');
      error.value = 'Could not load your todos.';
    } finally {
      loading.value = false;
    }
  }

  /// A new todo goes first, as on web. Throws if the save fails.
  Future<void> add(Todo todo) async {
    final saved = await _service.create(todo);
    items.value = List.unmodifiable([saved, ...items.value]);
    await _service.reorder([for (final item in items.value) item.id]);
  }

  Future<void> update(Todo todo) async =>
      items.update(await _service.update(todo));

  Future<void> remove(String id) async {
    await _service.delete(id);
    items.remove(id);
  }

  /// Moves at once, then saves the new order. If the save fails it reloads
  /// the saved order and throws, so the screen can say so.
  Future<void> move(int oldIndex, int newIndex) async {
    items.move(oldIndex, newIndex);
    try {
      await _service.reorder([for (final item in items.value) item.id]);
    } catch (e) {
      await load();
      rethrow;
    }
  }

  /// On sign-out.
  void clear() {
    items.value = const [];
    error.value = null;
  }

  void dispose() {
    items.dispose();
    loading.dispose();
    error.dispose();
  }
}
