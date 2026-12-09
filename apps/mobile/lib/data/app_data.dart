import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/dummy_data/dummy_activities.dart';
import 'package:dayflow/constants/dummy_data/dummy_clients.dart';
import 'package:dayflow/constants/dummy_data/dummy_links.dart';
import 'package:dayflow/constants/dummy_data/dummy_messages.dart';
import 'package:dayflow/constants/dummy_data/dummy_notes.dart';
import 'package:dayflow/constants/dummy_data/dummy_notifications.dart';
import 'package:dayflow/constants/dummy_data/dummy_projects.dart';
import 'package:dayflow/data/account_state.dart';
import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/data/reminder_data.dart';
import 'package:dayflow/data/task_data.dart';
import 'package:dayflow/data/todo_data.dart';
import 'package:dayflow/models/app_notification.dart';
import 'package:dayflow/models/chat_message.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/note.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/services/app_services.dart';
import 'package:dayflow/services/auth_service.dart';

export 'package:dayflow/data/app_data_scope.dart';

/// Everything the app shows. Reminders, tasks and todos come from Supabase;
/// the rest is still in memory, filled from the dummy data, and resets when
/// the app restarts. Those stores move to services one at a time.
class AppData {
  AppData({DateTime? now, ThemeMode? themeMode, AppServices? services})
    : this._(
        now ?? DateTime.now(),
        themeMode ?? _deviceTheme(),
        services ?? AppServices(),
      );

  /// The theme starts from the device.
  static ThemeMode _deviceTheme() =>
      PlatformDispatcher.instance.platformBrightness == Brightness.dark
      ? ThemeMode.dark
      : ThemeMode.light;

  AppData._(DateTime now, ThemeMode themeMode, AppServices services)
    : auth = services.auth,
      account = AccountState(themeMode: themeMode, now: now),
      reminders = ReminderData(services.reminders, services.alerts),
      tasks = TaskData(services.tasks),
      todos = TodoData(services.todos),
      notes = ListStore(DummyNotes.build(now)),
      activities = ListStore(DummyActivities.build(now)),
      messages = ListStore(DummyMessages.build(now)),
      notifications = ListStore(DummyNotifications.build(now));

  /// Sign in, sign up and sign out (Supabase Auth).
  final AuthService auth;
  final AccountState account;
  final projects = ListStore<Project>(DummyProjects.all);
  final clients = ListStore<Client>(DummyClients.all);
  final links = ListStore<ReferenceLink>(DummyLinks.all);
  final ListStore<Note> notes;
  final ListStore<ClientActivity> activities;
  final ListStore<ChatMessage> messages;
  final ListStore<AppNotification> notifications;
  final TaskData tasks;
  final TodoData todos;
  final ReminderData reminders;

  /// After sign-in and each return to the app: fetch what lives in Supabase.
  void loadAll() {
    reminders.load();
    reminders.keepFresh();
    tasks.load();
    todos.load();
  }

  /// On sign-out: forget it, and stop every reminder alert.
  void clearAll() {
    reminders.clear();
    tasks.clear();
    todos.clear();
  }

  /// A client project's company name, or "Personal" (as on web).
  String clientName(String? clientId) {
    if (clientId == null) return 'Personal';
    return clients.byId(clientId)?.company ?? 'Unknown client';
  }

  /// Deletes a project and everything kept with it.
  void deleteProject(String id) {
    links.removeWhere((link) => link.projectId == id);
    notes.removeWhere((note) => note.projectId == id);
    activities.removeWhere((activity) => activity.projectId == id);
    projects.remove(id);
  }

  /// Deletes a client and their Conversation. Their projects stay and
  /// become personal, as on web.
  void deleteClient(String id) {
    messages.removeWhere((message) => message.clientId == id);
    for (final project in projects.value.where((p) => p.clientId == id)) {
      projects.update(project.copyWith(clientId: () => null));
    }
    clients.remove(id);
  }

  void dispose() {
    account.dispose();
    reminders.dispose();
    tasks.dispose();
    todos.dispose();
    final lists = [projects, clients, links, notes, activities, messages];
    for (final store in [...lists, notifications]) {
      store.dispose();
    }
  }
}
