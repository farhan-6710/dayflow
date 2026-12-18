import 'package:flutter/foundation.dart';

import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/app_notification.dart';
import 'package:dayflow/services/notification_service.dart';

/// The unread notifications, newest first.
class NotificationData extends ListStore<AppNotification> {
  NotificationData(this._service) : super(const []);

  final NotificationService _service;

  /// Goes up on sign-out, so a load still running can't bring back old alerts.
  int _account = 0;

  /// A failure keeps the last list.
  Future<void> load() async {
    final account = _account;
    try {
      final items = await _service.fetchAll();
      if (account == _account) value = List.unmodifiable(items);
    } catch (e) {
      debugPrint('Loading notifications failed: $e');
    }
  }

  /// Only unread ones show, so a read one leaves the list.
  Future<void> markRead(AppNotification notification) async {
    await _service.markRead(notification.id);
    remove(notification.id);
  }

  void clear() {
    _account++;
    value = const [];
  }
}
