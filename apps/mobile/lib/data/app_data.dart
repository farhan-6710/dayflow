import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/account_state.dart';
import 'package:dayflow/data/notification_data.dart';
import 'package:dayflow/data/ordered_list.dart';
import 'package:dayflow/data/portal_data.dart';
import 'package:dayflow/data/reminder_data.dart';
import 'package:dayflow/data/server_list.dart';
import 'package:dayflow/models/has_id.dart';
import 'package:dayflow/services/activity_service.dart';
import 'package:dayflow/services/app_services.dart';
import 'package:dayflow/services/auth_service.dart';

export 'package:dayflow/data/app_data_relations.dart';
export 'package:dayflow/data/app_data_scope.dart';

/// Everything the app shows, from the Express API. Lists of one page (links,
/// activities, private notes) load when that page opens; the rest on sign-in.
class AppData {
  AppData({ThemeMode? themeMode, AppServices? services})
    : this._(themeMode ?? _deviceTheme(), services ?? AppServices());

  static ThemeMode _deviceTheme() =>
      PlatformDispatcher.instance.platformBrightness == Brightness.dark
      ? ThemeMode.dark
      : ThemeMode.light;

  AppData._(ThemeMode themeMode, this.services)
    : account = AccountState(services.profile, themeMode: themeMode);

  final AppServices services;
  final AccountState account;

  late final reminders = ReminderData(services.reminders, services.alerts);
  late final tasks = ServerList(
    services.tasks,
    name: 'tasks',
    fetchAll: services.tasks.fetchAll,
  );
  late final todos = OrderedList(
    services.todos,
    name: 'todos',
    fetchAll: services.todos.fetchAll,
    reorder: services.todos.reorder,
  );
  late final projects = ServerList(
    services.projects,
    name: 'projects',
    fetchAll: services.projects.fetchAll,
    newFirst: true,
  );
  late final clients = ServerList(
    services.clients,
    name: 'clients',
    fetchAll: services.clients.fetchAll,
  );
  late final notes = OrderedList(
    services.notes,
    name: 'notes',
    fetchAll: services.notes.fetchAll,
    reorder: services.notes.reorder,
  );
  late final links = ServerList(services.links, name: 'links', newFirst: true);
  late final activities = ServerList(services.activities, name: 'activities');
  late final clientNotes = ServerList(services.clientNotes, name: 'notes');
  late final notifications = NotificationData(services.notifications);
  late final portal = PortalData(services.portal, services.activities);

  /// Open client tasks and meetings over all projects, for Home.
  final openActivities = ValueNotifier<OpenActivities?>(null);

  late final _lists = <ServerList<HasId>>[
    ...[reminders, tasks, todos, projects, clients],
    ...[notes, links, activities, clientNotes],
  ];

  /// Sign in, sign up and sign out.
  AuthService get auth => services.auth;

  /// After sign-in and each return to the app.
  void loadAll() {
    account.load();
    for (final list in _lists) {
      if (list.fetchAll != null) list.load();
    }
    reminders.keepFresh();
    notifications.load();
    countOpenActivities();
  }

  Future<void> countOpenActivities() async {
    try {
      openActivities.value = await services.activities.fetchOpenCount();
    } catch (e) {
      debugPrint('Counting open activities failed: $e');
    }
  }

  /// On sign-out: forget everything, and stop every reminder alert.
  void clearAll() {
    for (final list in _lists) {
      list.clear();
    }
    notifications.clear();
    portal.clear();
    openActivities.value = null;
  }

  void dispose() {
    account.dispose();
    for (final list in _lists) {
      list.dispose();
    }
    notifications.dispose();
    portal.dispose();
    openActivities.dispose();
  }
}
