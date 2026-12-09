import 'package:flutter/foundation.dart';

import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/services/task_service.dart';

/// The signed-in user's calendar tasks, from Supabase. Saves go to the
/// database first; the list changes only once they worked.
class TaskData {
  TaskData(this._service);

  final TaskService _service;

  final items = ListStore<Task>(const []);
  final loading = ValueNotifier(false);

  /// Why the last load failed, or null.
  final error = ValueNotifier<String?>(null);

  /// Fetches every task (also picking up changes made on web).
  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      items.value = List.unmodifiable(await _service.fetchAll());
    } catch (e) {
      debugPrint('Loading tasks failed: $e');
      error.value = 'Could not load your tasks. Pull down to try again.';
    } finally {
      loading.value = false;
    }
  }

  /// Throws if the save fails, so the screen can say so.
  Future<void> add(Task task) async => items.add(await _service.create(task));

  Future<void> update(Task task) async =>
      items.update(await _service.update(task));

  Future<void> remove(String id) async {
    await _service.delete(id);
    items.remove(id);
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
