import 'package:dayflow/models/activity_message.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/app_services.dart';
import 'package:dayflow/services/chat_service.dart';
import 'package:dayflow/services/reminder_alerts.dart';

import 'fake_server.dart';

export 'fake_server.dart';

/// The app's real services, talking to a [FakeServer] instead of the network
/// and to no phone alerts.
class FakeServices extends AppServices {
  FakeServices(FakeServer server) : this._(ApiClient(client: server.client));

  FakeServices._(this._api)
    : super(
        api: _api,
        alerts: FakeReminderAlerts(),
        links: const Stream.empty(),
      );

  final ApiClient _api;

  @override
  ChatService get chat => _ChatWithoutSocket(_api);
}

class _ChatWithoutSocket extends ChatService {
  const _ChatWithoutSocket(super.api);

  @override
  void Function() listen({
    required void Function() onConnect,
    required void Function(ActivityMessage message) onMessage,
    required void Function(String id) onDeleted,
  }) => () {};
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
