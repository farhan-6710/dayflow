import 'dart:async';

import 'package:flutter/widgets.dart';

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

  /// How often an open app fetches again, as the web tab does.
  static const refreshEvery = Duration(minutes: 1);
  Timer? _refresh;

  /// While signed in and the app is in front, fetch every minute, so a
  /// reminder added on web gets its alert even if the app never closes.
  void keepFresh() {
    _refresh?.cancel();
    _refresh = Timer.periodic(refreshEvery, (_) {
      // Null until the app first changes state: on a fresh start it is in front.
      final state = WidgetsBinding.instance.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) load();
    });
  }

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

  /// Whether the phone lets the app show notifications at all.
  Future<bool> canNotify() => _alerts.canNotify();

  /// On sign-out: forget the list and stop every alert.
  Future<void> clear() async {
    _refresh?.cancel();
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
    _refresh?.cancel();
    items.dispose();
    loading.dispose();
    error.dispose();
  }
}
