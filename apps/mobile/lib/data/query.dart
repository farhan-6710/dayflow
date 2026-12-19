import 'package:flutter/foundation.dart';

import 'package:dayflow/services/api_client.dart';

/// Data from the server with its error, like `useQuery` on web. Widgets listen
/// to it (see `LoadView`). After a save, call [load] to refresh it.
class Query<T> extends ChangeNotifier {
  Query(this._fetch, {this.onLoaded});

  final Future<T> Function() _fetch;

  /// Runs after each load that worked.
  final void Function(T data)? onLoaded;

  /// Null until it has loaded.
  T? data;

  /// Why the last load failed, or null. The old [data] stays.
  String? error;

  /// The load that counts. A newer load, [clear] or [dispose] takes over, so a
  /// late answer can't bring back old data.
  int _current = 0;
  bool _isLoading = false;
  bool _isDisposed = false;

  Future<void> load() async {
    if (_isDisposed) return;
    final mine = ++_current;
    _isLoading = true;
    error = null;
    notifyListeners();
    try {
      final answer = await _fetch();
      if (mine != _current) return;
      data = answer;
      onLoaded?.call(answer);
    } catch (e) {
      debugPrint('Loading failed: $e');
      if (mine != _current) return;
      error = errorMessage(e);
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Shows a change at once, before the server's answer. A load that is still
  /// running started too early to know it, so it starts again.
  void setData(T newData) {
    if (_isDisposed) return;
    data = newData;
    notifyListeners();
    if (_isLoading) load();
  }

  /// On sign-out.
  void clear() {
    _current++;
    _isLoading = false;
    data = null;
    error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _current++;
    _isDisposed = true;
    super.dispose();
  }
}
