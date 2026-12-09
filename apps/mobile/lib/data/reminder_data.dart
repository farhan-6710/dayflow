import 'package:flutter/foundation.dart';

import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/reminder_alerts.dart';
import 'package:dayflow/services/reminder_service.dart';

/// The signed-in user's reminders, from Supabase, with the phone's alerts
/// kept in step: every load and every change schedules them again.
class ReminderData {
  ReminderData(this._service, this._alerts);

  final ReminderService _service;
  final ReminderAlerts _alerts;

  final items = ListStore<Reminder>(const []);
  final loading = ValueNotifier(false);

  /// Why the last load failed, or null.
  final error = ValueNotifier<String?>(null);

  /// Fetches the list (also catching changes made on web) and reschedules.
  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      items.value = List.unmodifiable(await _service.fetchAll());
      await _scheduleAlerts();
    } catch (e) {
      debugPrint('Loading reminders failed: $e');
      error.value = 'Could not load your reminders. Pull down to try again.';
    } finally {
      loading.value = false;
    }
  }

  /// Saves, then shows it. Throws if the save fails, so the screen can say so.
  Future<void> add(Reminder reminder) async {
    items.add(await _service.create(reminder));
    await _scheduleAlerts();
  }

  Future<void> update(Reminder reminder) async {
    items.update(await _service.update(reminder));
    await _scheduleAlerts();
  }

  Future<void> remove(String id) async {
    await _service.delete(id);
    items.remove(id);
    await _scheduleAlerts();
  }

  /// Whether alerts can fire at the exact minute, and the screen that allows it.
  Future<bool> canAlertOnTime() => _alerts.canAlertOnTime();
  Future<void> askToAlertOnTime() => _alerts.askToAlertOnTime();

  /// On sign-out: forget the list and stop every alert.
  Future<void> clear() async {
    items.value = const [];
    error.value = null;
    await _alerts.cancelAll();
  }

  /// The save already worked, so a failure here is logged, not thrown:
  /// the next load (app start or resume) schedules again.
  Future<void> _scheduleAlerts() async {
    try {
      await _alerts.scheduleAll(items.value);
    } catch (e) {
      debugPrint('Scheduling reminder alerts failed: $e');
    }
  }

  void dispose() {
    items.dispose();
    loading.dispose();
    error.dispose();
  }
}
