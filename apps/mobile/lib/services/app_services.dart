import 'package:dayflow/services/auth_service.dart';
import 'package:dayflow/services/reminder_alerts.dart';
import 'package:dayflow/services/reminder_service.dart';
import 'package:dayflow/services/task_service.dart';
import 'package:dayflow/services/todo_service.dart';

/// Everything the app talks to outside itself. Tests pass fakes.
class AppServices {
  AppServices({
    AuthService? auth,
    ReminderService? reminders,
    ReminderAlerts? alerts,
    TaskService? tasks,
    TodoService? todos,
  }) : auth = auth ?? AuthService(),
       tasks = tasks ?? TaskService(),
       todos = todos ?? TodoService(),
       reminders = reminders ?? ReminderService(),
       alerts = alerts ?? ReminderAlerts();

  final AuthService auth;
  final ReminderService reminders;
  final ReminderAlerts alerts;
  final TaskService tasks;
  final TodoService todos;
}
