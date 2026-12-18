import 'package:flutter/foundation.dart';

import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/has_id.dart';
import 'package:dayflow/services/list_service.dart';

/// A list from the server. Saves go to the server first; the list changes
/// only once they worked, and a failed save throws, so the screen can say so.
class ServerList<T extends HasId> extends ListStore<T> {
  /// [name] is used in messages: "Could not load your tasks".
  ServerList(
    this._service, {
    required this.name,
    this.fetchAll,
    this.newFirst = false,
  }) : super(const []);

  final ListService<T> _service;
  final String name;

  /// Loads the whole list. Null for a list that loads one page's items at a
  /// time, through [loadPart].
  final Future<List<T>> Function()? fetchAll;

  /// Whether the server puts a new item at the top.
  final bool newFirst;

  final loading = ValueNotifier(false);

  /// Why the last load failed, or null.
  final error = ValueNotifier<String?>(null);

  /// Goes up on sign-out, so a load that is still running can't bring one
  /// account's items to the next.
  int _account = 0;

  /// Everything a screen that shows loading and errors listens to.
  Listenable get changes => Listenable.merge([this, loading, error]);

  /// Fetches the list, also picking up changes made on web.
  Future<void> load() => loadPart(fetchAll!, (_) => true);

  /// Fetches the items [belongs] matches, such as one project's links, and
  /// keeps the others.
  Future<void> loadPart(
    Future<List<T>> Function() fetch,
    bool Function(T item) belongs,
  ) async {
    final account = _account;
    loading.value = true;
    error.value = null;
    try {
      final items = await fetch();
      if (account != _account) return;
      value = List.unmodifiable([...value.where((i) => !belongs(i)), ...items]);
    } catch (e) {
      debugPrint('Loading $name failed: $e');
      if (account == _account) error.value = 'Could not load your $name.';
    } finally {
      if (account == _account) loading.value = false;
    }
  }

  Future<T> create(T item) async {
    final saved = await _service.create(item);
    newFirst ? value = List.unmodifiable([saved, ...value]) : add(saved);
    return saved;
  }

  Future<T> save(T item) async {
    final saved = await _service.update(item);
    update(saved);
    return saved;
  }

  Future<void> delete(T item) async {
    await _service.delete(item);
    remove(item.id);
  }

  /// On sign-out.
  void clear() {
    _account++;
    value = const [];
    loading.value = false;
    error.value = null;
  }

  @override
  void dispose() {
    loading.dispose();
    error.dispose();
    super.dispose();
  }
}
