import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/utils/date_formatters.dart';

import 'fake_tables.dart';

/// What the fake server answers for the pages that ask for a part of a list.
extension FakeReads on FakeTables {
  /// The answer to one "GET /path", or null when it is none of these.
  Object? read(String name, Map<String, String> filters) => switch (name) {
    'GET /tasks' => _tasks(filters),
    'GET /home-tasks' => _homeTasks(),
    'GET /tasks/search' => _searchTasks(filters),
    'GET /notes/search' => _searchNotes(filters['query'] ?? ''),
    'GET /activities' => _activities(filters),
    'GET /portal/projects' => _portalProjects(),
    'GET /portal/activities' => _activities({'project_id': 'p2'}),
    // Only project p2 is shared
    'GET /portal/tasks' =>
      filters['project_id'] == 'p2' ? _tasks(filters) : const <Json>[],
    _ => null,
  };

  /// Whether [day] is in the period and the row on the project, when asked.
  bool _isWanted(Json row, String? day, Map<String, String> filters) {
    final from = filters['from'] ?? '';
    final to = filters['to'] ?? '9999';
    final projectId = filters['project_id'];
    if (projectId != null && row['project_id'] != projectId) return false;
    if (!filters.containsKey('from') && !filters.containsKey('to')) return true;
    return day != null && day.compareTo(from) >= 0 && day.compareTo(to) <= 0;
  }

  List<Json> _tasks(Map<String, String> filters) => [
    for (final row in table('/tasks'))
      if (_isWanted(row, row['due_date'] as String?, filters)) withProject(row),
  ];

  static String _today() => DateFormatters.isoDate(DateTime.now());
  static bool _isOpen(Json task) => task['status'] != 'done';
  static String _due(Json task) => task['due_date'] as String? ?? '9999';

  /// "Overdue" and "upcoming" are open tasks, the nearest day first.
  Json _homeTasks() {
    final today = _today();
    final open = _tasks(const {}).where(_isOpen);
    final overdue = [
      for (final task in open)
        if (_due(task).compareTo(today) < 0) task,
    ]..sort((a, b) => _due(b).compareTo(_due(a)));
    final upcoming = [
      for (final task in open)
        if (task['due_date'] != null && _due(task).compareTo(today) > 0) task,
    ]..sort((a, b) => _due(a).compareTo(_due(b)));
    return {
      'total_tasks': table('/tasks').length,
      'today_tasks': _tasks({'from': today, 'to': today}),
      'overdue_tasks': overdue.take(4).toList(),
      'total_overdue_tasks': overdue.length,
      'upcoming_tasks': upcoming.take(4).toList(),
      'total_upcoming_tasks': upcoming.length,
    };
  }

  Json _searchTasks(Map<String, String> filters) {
    final found = [
      for (final task in _tasks(filters))
        if (_hasStatus(task, filters) &&
            '${task['title']}'.toLowerCase().contains(filters['query'] ?? ''))
          task,
    ]..sort((a, b) => _due(a).compareTo(_due(b)));
    return {'tasks': found.take(10).toList(), 'total_tasks': found.length};
  }

  static bool _hasStatus(Json task, Map<String, String> filters) =>
      switch (filters['status']) {
        null => true,
        'open' => _isOpen(task),
        'overdue' => _isOpen(task) && _due(task).compareTo(_today()) < 0,
        final status => task['status'] == status,
      };

  Json _searchNotes(String query) {
    final found = [
      for (final note in table('/notes'))
        if ('${note['title']} ${note['body']}'.toLowerCase().contains(query))
          {...withProject(note), 'snippet': note['body']},
    ];
    return {'notes': found.take(10).toList(), 'total_notes': found.length};
  }

  /// One project, shared with the user by a freelancer.
  List<Json> _portalProjects() => [
    for (final row in table('/projects'))
      if (row['id'] == 'p2')
        {
          'id': row['id'],
          'name': row['name'],
          'color_hex': row['color_hex'],
          'provider_name': 'Asha',
        },
  ];

  /// The client tasks and meetings, each with its project's client.
  Json _activities(Map<String, String> filters) => {
    for (final (kind, day) in [
      ('tasks', 'eta_date'),
      ('meetings', 'from_date'),
    ])
      kind: [
        for (final row in table('/activities/$kind'))
          if (_isWanted(row, row[day] as String?, filters))
            {...row, 'client_id': withProject(row)['client_id']},
      ],
  };
}
