import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/query.dart';
import 'package:dayflow/models/profile.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/services/chat_service.dart';
import 'package:dayflow/services/client_service.dart';
import 'package:dayflow/services/portal_service.dart';
import 'package:dayflow/services/profile_service.dart';
import 'package:dayflow/services/project_service.dart';
import 'package:dayflow/services/reminder_alerts.dart';
import 'package:dayflow/services/reminder_service.dart';
import 'package:dayflow/services/session_store.dart';
import 'package:dayflow/services/task_service.dart';
import 'package:dayflow/services/todo_service.dart';
import 'package:dayflow/features/assistant/assistant_chat.dart';

/// The data that several screens show. What only one page shows, such as a
/// project's notes, is a [Query] in that page.
class AppData {
  /// Tests pass fakes for the phone's alerts and the live chat.
  AppData({ReminderAlerts? alerts, this.openChat = connectToChat})
    : alerts = alerts ?? ReminderAlerts();

  final ReminderAlerts alerts;
  final ChatConnector openChat;

  final profile = Query(getProfile);
  final pageTransitions = Query(getPageTransitions);
  final tasks = Query(getTasks);
  final todos = Query(getTodos);
  final projects = Query(getProjects);
  final clients = Query(getClients);

  /// Whether this user is someone's client, so the client portal opens.
  final isClient = Query(linkPortalUser);

  /// The chat with Flowy. It lasts until sign-out.
  final assistant = AssistantChat();

  /// Every load also schedules the phone's alerts again.
  late final reminders = Query(getReminders, onLoaded: _scheduleAlerts);

  late final List<Query<Object?>> _queries = [
    ...[profile, pageTransitions, tasks, todos],
    ...[projects, clients, reminders, isClient],
  ];

  Timer? _reminderTimer;

  /// On sign-in: shows who it is, loads everything, and keeps the reminders
  /// fresh. A reminder added on web then gets its alert while the app is open.
  void start() {
    showLogin(api.session.value!);
    loadAll();
    _reminderTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      final state = WidgetsBinding.instance.lifecycleState;
      if (state == null || state == AppLifecycleState.resumed) reminders.load();
    });
  }

  Future<void> loadAll() =>
      Future.wait([for (final query in _queries) query.load()]);

  /// The name and email of the login, until the saved profile has loaded.
  void showLogin(Session session) {
    final login = Profile.fromLogin(session.user);
    profile.setData(login.copyWith(name: profile.data?.name));
  }

  /// On sign-out: forgets everything and stops every alert.
  void clear() {
    _reminderTimer?.cancel();
    assistant.reset();
    for (final query in _queries) {
      query.clear();
    }
    alerts.cancelAll().catchError(
      (Object e) => debugPrint('Stopping reminder alerts failed: $e'),
    );
  }

  /// A failure is only logged: the next load schedules again.
  Future<void> _scheduleAlerts(List<Reminder> reminders) async {
    try {
      await alerts.scheduleAll(reminders);
    } catch (e) {
      debugPrint('Scheduling reminder alerts failed: $e');
    }
  }

  void dispose() {
    _reminderTimer?.cancel();
    assistant.dispose();
    for (final query in _queries) {
      query.dispose();
    }
  }
}

/// Makes the [AppData] reachable from any widget: `AppDataScope.of(context)`.
class AppDataScope extends InheritedWidget {
  const AppDataScope({super.key, required this.data, required super.child});

  final AppData data;

  static AppData of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppDataScope>()!.data;

  // The AppData object never changes. Its queries tell their own listeners
  @override
  bool updateShouldNotify(AppDataScope oldWidget) => data != oldWidget.data;
}
