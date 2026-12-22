import 'package:dayflow/services/api_client.dart';

import 'fake_tables.dart';

/// What the fake server answers for the portal and My Calendar.
extension FakeReads on FakeTables {
  /// The tasks on the shared project, as `GET /portal/tasks` answers.
  List<Json> portalTasks() => [
    for (final row in table('/tasks'))
      if (row['project_id'] == 'p2') withProject(row),
  ];

  /// One project, shared with the user by a freelancer.
  List<Json> portalProjects() => [
    for (final row in table('/projects'))
      if (row['id'] == 'p2')
        {
          'id': row['id'],
          'name': row['name'],
          'color_hex': row['color_hex'],
          'provider_name': 'Asha',
        },
  ];

  /// One project's activities, or every one (for My Calendar) without
  /// [projectId], each with its project's client.
  Json activities(String? projectId) => {
    for (final kind in ['tasks', 'meetings'])
      kind: [
        for (final row in table('/activities/$kind'))
          if (projectId == null || row['project_id'] == projectId)
            {...row, 'client_id': withProject(row)['client_id']},
      ],
  };
}
