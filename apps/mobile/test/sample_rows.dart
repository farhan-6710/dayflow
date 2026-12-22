import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/services/api_client.dart';

import 'dummy_data/dummy_activities.dart';
import 'dummy_data/dummy_clients.dart';
import 'dummy_data/dummy_links.dart';
import 'dummy_data/dummy_notes.dart';
import 'dummy_data/dummy_projects.dart';
import 'dummy_data/dummy_reminders.dart';
import 'dummy_data/dummy_tasks.dart';
import 'dummy_data/dummy_todos.dart';

/// The dummy data as rows of the API, by path.
Map<String, List<Json>> sampleRows() {
  final now = DateTime.now();
  String ago(Duration time) => now.subtract(time).toUtc().toIso8601String();
  final activities = DummyActivities.build(now);
  return {
    '/tasks': [
      for (final item in DummyTasks.build(now))
        {'id': item.id, ...item.toJson()},
    ],
    '/todos': [
      for (final item in DummyTodos.all)
        {
          'id': item.id,
          'status': item.isDone ? 'completed' : 'pending',
          ...item.toJson(),
        },
    ],
    '/reminders': [
      for (final item in DummyReminders.all) {'id': item.id, ...item.toJson()},
    ],
    '/clients': [
      for (final (id, company, isActive) in dummyClients)
        {'id': id, 'company_name': company, 'is_active': isActive},
    ],
    '/projects': [
      for (final (id, name, clientId, color, isActive) in dummyProjects)
        {
          'id': id,
          'name': name,
          'project_for': clientId,
          'color_hex': color,
          'is_active': isActive,
          'created_at': ago(const Duration(days: 60)),
          'updated_at': ago(const Duration(days: 7)),
        },
    ],
    '/notes': [
      for (final item in DummyNotes.all) {'id': item.id, ...item.toJson()},
    ],
    '/project-links': [
      for (final item in DummyLinks.all) {'id': item.id, ...item.toJson()},
    ],
    '/activities/tasks': [
      for (final item in activities.whereType<ActivityTask>())
        {'id': item.id, ...item.toJson()},
    ],
    '/activities/meetings': [
      for (final item in activities.whereType<ActivityMeeting>())
        {'id': item.id, ...item.toJson(), 'meet_link': item.meetLink},
    ],
    '/activities/messages': [
      {
        'id': 'g1',
        'project_id': 'p2',
        'raised_by': 'client',
        'body': 'Can we see the gift card page today?',
        'created_at': ago(const Duration(hours: 2)),
      },
      {
        'id': 'g2',
        'project_id': 'p2',
        'raised_by': 'workspace',
        'body': 'Yes, the preview is ready.',
        'client_reaction': '🎉',
        'created_at': ago(const Duration(hours: 1)),
      },
    ],
  };
}
