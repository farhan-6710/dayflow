import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/db.dart';
import 'package:dayflow/services/reminder_mapping.dart';

/// Reads and writes the signed-in user's `reminders` rows. RLS limits every
/// call to the user's own rows, as on web (`services/remindersService.ts`).
class ReminderService {
  SupabaseClient get _client => Supabase.instance.client;

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('You are signed out.');
    return user.id;
  }

  Future<List<Reminder>> fetchAll() async {
    final rows = await _client
        .from(Db.reminders)
        .select(Db.reminderColumns)
        .eq('user_id', _userId)
        .order('created_at', ascending: true);
    return rows.map(ReminderMapping.fromRow).toList();
  }

  /// Saves a new reminder and returns it with the id the database gave it.
  Future<Reminder> create(Reminder reminder) async {
    final row = await _client
        .from(Db.reminders)
        .insert({...ReminderMapping.toRow(reminder), 'user_id': _userId})
        .select(Db.reminderColumns)
        .single();
    return ReminderMapping.fromRow(row);
  }

  Future<Reminder> update(Reminder reminder) async {
    final row = await _client
        .from(Db.reminders)
        .update(ReminderMapping.toRow(reminder))
        .eq('id', reminder.id)
        .select(Db.reminderColumns)
        .single();
    return ReminderMapping.fromRow(row);
  }

  Future<void> delete(String id) =>
      _client.from(Db.reminders).delete().eq('id', id);
}
