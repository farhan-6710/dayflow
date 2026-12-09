import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import 'package:dayflow/constants/demo_account.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/services/reminder_alerts.dart';

/// Accepts only the demo account, like the real project would.
class FakeAuthService implements AuthService {
  final _changes = StreamController<AuthAccount?>.broadcast();
  AuthAccount? _account;
  String _password = DemoAccount.password;

  @override
  Stream<AuthAccount?> get changes async* {
    yield _account; // The real stream replays the session first.
    yield* _changes.stream;
  }

  @override
  Future<void> signInWithEmail(String email, String password) async {
    if (email.trim() != DemoAccount.email || password != _password) {
      throw const AuthException('Invalid login credentials');
    }
    _changes.add(_account = (email: email, name: DemoAccount.name));
  }

  @override
  Future<void> signInWithGoogle() async {}

  @override
  Future<bool> signUp(String name, String email, String password) async => true;

  @override
  Future<void> updatePassword(String password) async => _password = password;

  @override
  Future<void> updateEmail(String email) async {}

  @override
  Future<void> signOut() async => _changes.add(_account = null);
}

/// Schedules nothing; counts what it was asked to schedule.
class FakeReminderAlerts implements ReminderAlerts {
  int scheduled = 0;

  @override
  Future<void> scheduleAll(List<Reminder> reminders) async =>
      scheduled = reminders.length;

  @override
  Future<void> cancelAll() async => scheduled = 0;

  @override
  Future<bool> canAlertOnTime() async => true;

  @override
  Future<void> askToAlertOnTime() async {}

  @override
  Future<bool> canNotify() async => true;
}
