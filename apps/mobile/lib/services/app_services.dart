import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/services/chat_service.dart';
import 'package:dayflow/services/client_note_service.dart';
import 'package:dayflow/services/client_service.dart';
import 'package:dayflow/services/link_service.dart';
import 'package:dayflow/services/note_service.dart';
import 'package:dayflow/services/notification_service.dart';
import 'package:dayflow/services/portal_service.dart';
import 'package:dayflow/services/profile_service.dart';
import 'package:dayflow/services/project_service.dart';
import 'package:dayflow/services/reminder_alerts.dart';
import 'package:dayflow/services/reminder_service.dart';
import 'package:dayflow/services/task_service.dart';
import 'package:dayflow/services/todo_service.dart';

/// Everything the app talks to outside itself: the API, through one
/// [ApiClient], and the phone's alerts. Tests pass an API without a network.
class AppServices {
  AppServices({ApiClient? api, ReminderAlerts? alerts, Stream<Uri>? links})
    : this._(api ?? ApiClient(), alerts ?? ReminderAlerts(), links);

  AppServices._(this._api, this.alerts, Stream<Uri>? links)
    : auth = AuthService(_api, links: links);

  final ApiClient _api;
  final AuthService auth;
  final ReminderAlerts alerts;

  late final activities = ActivityService(_api);
  late final chat = ChatService(_api);
  late final clientNotes = ClientNoteService(_api);
  late final clients = ClientService(_api);
  late final links = LinkService(_api);
  late final notes = NoteService(_api);
  late final notifications = NotificationService(_api);
  late final portal = PortalService(_api);
  late final profile = ProfileService(_api);
  late final projects = ProjectService(_api);
  late final reminders = ReminderService(_api);
  late final tasks = TaskService(_api);
  late final todos = TodoService(_api);
}
