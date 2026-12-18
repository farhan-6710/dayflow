import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/list_service.dart';
import 'package:dayflow/services/reminder_mapping.dart';

/// The daily reminders (`/reminders`).
class ReminderService implements ListService<Reminder> {
  const ReminderService(this._api);

  final ApiClient _api;

  Future<List<Reminder>> fetchAll() async =>
      (await _api.rows('/reminders')).map(ReminderMapping.fromRow).toList();

  @override
  Future<Reminder> create(Reminder item) async => ReminderMapping.fromRow(
    await _api.row('POST', '/reminders', body: ReminderMapping.toRow(item)),
  );

  @override
  Future<Reminder> update(Reminder item) async => ReminderMapping.fromRow(
    await _api.row(
      'PUT',
      '/reminders/${item.id}',
      body: ReminderMapping.toRow(item),
    ),
  );

  @override
  Future<void> delete(Reminder item) =>
      _api.row('DELETE', '/reminders/${item.id}');
}
