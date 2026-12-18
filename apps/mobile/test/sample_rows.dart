import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/activity_mapping.dart';
import 'package:dayflow/services/client_service.dart';
import 'package:dayflow/services/link_service.dart';
import 'package:dayflow/services/note_service.dart';
import 'package:dayflow/services/project_service.dart';
import 'package:dayflow/services/reminder_mapping.dart';
import 'package:dayflow/services/session_store.dart';
import 'package:dayflow/services/work_item_mapping.dart';

import 'dummy_data/dummy_activities.dart';
import 'dummy_data/dummy_client_notes.dart';
import 'dummy_data/dummy_clients.dart';
import 'dummy_data/dummy_links.dart';
import 'dummy_data/dummy_notes.dart';
import 'dummy_data/dummy_notifications.dart';
import 'dummy_data/dummy_projects.dart';
import 'dummy_data/dummy_reminders.dart';
import 'dummy_data/dummy_tasks.dart';
import 'dummy_data/dummy_todos.dart';

/// The dummy data as rows of the API, by path.
Map<String, List<Json>> sampleRows() {
  final now = DateTime.now();
  String stamp(DateTime date) => date.toUtc().toIso8601String();
  final activities = DummyActivities.build(now);
  List<Json> ofKind(ActivityKind kind) => [
    for (final item in activities)
      if (item.kind == kind) {'id': item.id, ...ActivityMapping.toRow(item)},
  ];
  return {
    '/tasks': [
      for (final item in DummyTasks.build(now))
        {'id': item.id, ...WorkItemMapping.taskToRow(item)},
    ],
    '/todos': [
      for (final item in DummyTodos.all)
        {'id': item.id, ...WorkItemMapping.todoToRow(item)},
    ],
    '/reminders': [
      for (final item in DummyReminders.all)
        {'id': item.id, ...ReminderMapping.toRow(item)},
    ],
    '/clients': [
      for (final item in DummyClients.all)
        {
          'id': item.id,
          'portal_enabled': item.hasSignedIn,
          'auth_user_id': item.hasSignedIn ? 'u1' : null,
          ...ClientService.toRow(item),
        },
    ],
    '/projects': [
      for (final item in DummyProjects.all)
        {
          'id': item.id,
          'is_active': item.isActive,
          'created_at': stamp(item.createdAt),
          'updated_at': stamp(item.updatedAt),
          ...ProjectService.toRow(item),
        },
    ],
    '/notes': [
      for (final item in DummyNotes.build(now))
        {
          'id': item.id,
          'updated_at': stamp(item.updatedAt),
          ...NoteService.toRow(item),
        },
    ],
    '/project-links': [
      for (final item in DummyLinks.all)
        {'id': item.id, ...LinkService.toRow(item)},
    ],
    '/client-messages': [
      for (final item in DummyClientNotes.build(now))
        {
          'id': item.id,
          'client_id': item.clientId,
          'body': item.body,
          'created_at': stamp(item.writtenAt),
          'updated_at': stamp(item.isEdited ? now : item.writtenAt),
        },
    ],
    '/notifications': [
      for (final item in DummyNotifications.build(now))
        {
          'id': item.id,
          'notification_type': item.type.name,
          'title': item.title,
          'message': item.message,
          'created_at': stamp(item.createdAt),
        },
    ],
    '/activities/tasks': ofKind(ActivityKind.task),
    '/activities/meetings': ofKind(ActivityKind.meeting),
    '/activities/messages': [
      {
        'id': 'g1',
        'project_id': 'p2',
        'raised_by': 'client',
        'body': 'Can we see the gift card page today?',
        'created_at': stamp(now.subtract(const Duration(hours: 2))),
      },
      {
        'id': 'g2',
        'project_id': 'p2',
        'raised_by': 'workspace',
        'body': 'Yes, the preview is ready.',
        'client_reaction': '🎉',
        'created_at': stamp(now.subtract(const Duration(hours: 1))),
      },
    ],
  };
}
