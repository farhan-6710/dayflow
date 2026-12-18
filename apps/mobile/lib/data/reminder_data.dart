import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:dayflow/data/server_list.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/reminder_alerts.dart';
import 'package:dayflow/services/reminder_service.dart';

/// The reminders, with the phone's alerts kept in step: every load and every
/// change schedules them again.
class ReminderData extends ServerList<Reminder> {
  ReminderData(ReminderService super.service, this._alerts)
    : super(name: 'reminders', fetchAll: service.fetchAll);

  final ReminderAlerts _alerts;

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

  @override
  Future<void> load() async {
    await super.load();
    if (error.value == null) await _scheduleAlerts();
  }

  @override
  Future<Reminder> create(Reminder item) async {
    final saved = await super.create(item);
    await _scheduleAlerts();
    return saved;
  }

  @override
  Future<Reminder> save(Reminder item) async {
    final saved = await super.save(item);
    await _scheduleAlerts();
    return saved;
  }

  @override
  Future<void> delete(Reminder item) async {
    await super.delete(item);
    await _scheduleAlerts();
  }

  /// Whether alerts can fire at the exact minute, and the screen that allows it.
  Future<bool> canAlertOnTime() => _alerts.canAlertOnTime();
  Future<void> askToAlertOnTime() => _alerts.askToAlertOnTime();

  /// Whether the phone lets the app show notifications at all.
  Future<bool> canNotify() => _alerts.canNotify();

  /// On sign-out: forget the list and stop every alert.
  @override
  void clear() {
    _refresh?.cancel();
    super.clear();
    _alerts.cancelAll().catchError(
      (Object e) => debugPrint('Stopping reminder alerts failed: $e'),
    );
  }

  /// The save already worked, so a failure here is logged, not thrown:
  /// the next load (app start or resume) schedules again.
  Future<void> _scheduleAlerts() async {
    try {
      await _alerts.scheduleAll(value);
    } catch (e) {
      debugPrint('Scheduling reminder alerts failed: $e');
    }
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }
}
