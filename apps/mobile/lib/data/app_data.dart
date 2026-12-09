import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/dummy_data/dummy_activities.dart';
import 'package:dayflow/constants/dummy_data/dummy_clients.dart';
import 'package:dayflow/constants/dummy_data/dummy_links.dart';
import 'package:dayflow/constants/dummy_data/dummy_messages.dart';
import 'package:dayflow/constants/dummy_data/dummy_notes.dart';
import 'package:dayflow/constants/dummy_data/dummy_notifications.dart';
import 'package:dayflow/constants/dummy_data/dummy_projects.dart';
import 'package:dayflow/constants/dummy_data/dummy_reminders.dart';
import 'package:dayflow/constants/dummy_data/dummy_tasks.dart';
import 'package:dayflow/constants/dummy_data/dummy_todos.dart';
import 'package:dayflow/data/account_state.dart';
import 'package:dayflow/data/list_store.dart';
import 'package:dayflow/models/app_notification.dart';
import 'package:dayflow/models/chat_message.dart';
import 'package:dayflow/models/client.dart';
import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/note.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/models/reference_link.dart';
import 'package:dayflow/models/reminder.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/models/todo.dart';

/// Everything the app shows, kept in memory and filled from the dummy data.
/// It resets when the app restarts. When Supabase arrives, these stores load
/// from services instead and the screens stay the same.
class AppData {
  AppData({DateTime? now, ThemeMode themeMode = ThemeMode.light})
    : this._(now ?? DateTime.now(), themeMode);

  AppData._(DateTime now, ThemeMode themeMode)
    : account = AccountState(themeMode: themeMode, now: now),
      tasks = ListStore(DummyTasks.build(now)),
      notes = ListStore(DummyNotes.build(now)),
      activities = ListStore(DummyActivities.build(now)),
      messages = ListStore(DummyMessages.build(now)),
      notifications = ListStore(DummyNotifications.build(now));

  final AccountState account;
  final projects = ListStore<Project>(DummyProjects.all);
  final clients = ListStore<Client>(DummyClients.all);
  final links = ListStore<ReferenceLink>(DummyLinks.all);
  final ListStore<Note> notes;
  final ListStore<ClientActivity> activities;
  final ListStore<ChatMessage> messages;
  final ListStore<AppNotification> notifications;
  final ListStore<Task> tasks;
  final todos = ListStore<Todo>(DummyTodos.all);
  final reminders = ListStore<Reminder>(DummyReminders.all);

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
    final lists = [projects, clients, links, notes, activities, messages];
    for (final store in [...lists, notifications, tasks, todos, reminders]) {
      store.dispose();
    }
  }
}

/// Makes one [AppData] reachable from any widget below it: `AppDataScope.of(context)`.
/// Widgets listen to the single store they show, so only they rebuild.
class AppDataScope extends InheritedWidget {
  const AppDataScope({super.key, required this.data, required super.child});

  final AppData data;

  static AppData of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppDataScope>()!.data;

  // The AppData object never changes; its stores notify their own listeners.
  @override
  bool updateShouldNotify(AppDataScope oldWidget) => data != oldWidget.data;
}
