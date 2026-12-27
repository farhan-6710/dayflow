import 'dart:async';

import 'package:dayflow/data/query.dart';
import 'package:dayflow/data/session_store.dart';
import 'package:dayflow/features/assistant/assistant_chat.dart';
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
import 'package:dayflow/services/task_service.dart';
import 'package:dayflow/services/todo_service.dart';
import 'package:material_ui/material_ui.dart';

export 'package:dayflow/data/app_data_scope.dart';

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
  final homeTasks = Query(getHomeTasks);
  final todos = Query(getTodos);
  final projects = Query(getProjects);
  final clients = Query(getClients);

  /// Whether this user is someone's client, so the client portal opens.
  final isClient = Query(checkPortalAccess);

  /// The chat with Flowy. It lasts until sign-out.
  final assistant = AssistantChat();

  /// Every load also schedules the phone's alerts again.
  late final reminders = Query(getReminders, onLoaded: _scheduleAlerts);

  late final List<Query<Object?>> _queries = [
    profile,
    pageTransitions,
    homeTasks,
    todos,
    projects,
    clients,
    reminders,
    isClient,
  ];

  /// Every list of tasks, also of open pages. [loadTasks] loads them again.
  late final taskQueries = <Query<Object?>>{homeTasks};

  Timer? _everyMinute;

  /// On sign-in: shows the user, loads everything, keeps the reminders fresh.
  void start() {
    showLogin(api.session.value!);
    loadAll();
    _everyMinute = Timer.periodic(const Duration(minutes: 1), (_) {
      final state = WidgetsBinding.instance.lifecycleState;
      if (state != null && state != AppLifecycleState.resumed) return;
      reminders.load();
      // After midnight, "today" is another day
      final now = DateTime.now();
      final day = homeTasks.data?.day ?? now;
      if (!DateUtils.isSameDay(day, now)) homeTasks.load();
    });
  }

  Future<void> loadAll() => Future.wait([
    for (final query in {..._queries, ...taskQueries}) query.load(),
  ]);

  Future<void> loadTasks() =>
      Future.wait([for (final query in taskQueries) query.load()]);

  /// The name and email of the login, until the saved profile has loaded.
  void showLogin(Session session) {
    final login = Profile.fromLogin(session.user);
    profile.setData(login.copyWith(name: profile.data?.name));
  }

  /// On sign-out: forgets everything and stops every alert.
  void clear() {
    _everyMinute?.cancel();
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
    _everyMinute?.cancel();
    assistant.dispose();
    for (final query in _queries) {
      query.dispose();
    }
  }
}
