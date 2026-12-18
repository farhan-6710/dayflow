import 'package:dayflow/models/project.dart';

/// Dummy projects. Two are inactive and one is personal (no client), so the
/// filters and the "Personal" label have something to show.
abstract final class DummyProjects {
  static final all = [
    _project('p1', 'Testing site', 'c11', '#b57ee5', DateTime(2026, 3, 2)),
    _project(
      'p2',
      'Eat Rite site upkeep',
      'c2',
      '#16a34a',
      DateTime(2026, 4, 11),
    ),
    _project(
      'p3',
      'Saptagiri hotel site',
      'c3',
      '#c2263c',
      DateTime(2026, 5, 6),
    ),
    _project(
      'p4',
      'Mantoor site upkeep',
      'c5',
      '#d99a0b',
      DateTime(2026, 5, 20),
    ),
    _project('p5', 'Infinity NYC site', 'c4', '#7d7468', DateTime(2026, 6, 3)),
    _project('p6', 'Nick Roofing site', 'c6', '#2f4a73', DateTime(2026, 6, 18)),
    _project(
      'p7',
      'Yash Computers site',
      'c7',
      '#2f6fe0',
      DateTime(2026, 7, 1),
    ),
    _project(
      'p8',
      'Almo product catalogue',
      'c1',
      '#cf7a45',
      DateTime(2026, 7, 22),
    ),
    _project(
      'p9',
      'Green Leaf booking app',
      'c8',
      '#16a34a',
      DateTime(2026, 8, 5),
    ),
    _project(
      'p10',
      'Brightside brand refresh',
      'c9',
      '#b57ee5',
      DateTime(2026, 8, 30),
    ),
    _project(
      'p11',
      'Harbor newsletter',
      'c10',
      '#2f6fe0',
      DateTime(2026, 9, 12),
    ),
    _project(
      'p12',
      'Personal portfolio',
      null,
      '#7d7468',
      DateTime(2026, 9, 25),
    ),
    _project(
      'p13',
      'Saptagiri menu update',
      'c3',
      '#d99a0b',
      DateTime(2026, 10, 8),
    ),
    _project(
      'p14',
      'Old Eat Rite landing page',
      'c2',
      '#c2263c',
      DateTime(2026, 2, 1),
      isActive: false,
    ),
    _project(
      'p15',
      'Mantoor intranet pilot',
      'c5',
      '#2f4a73',
      DateTime(2026, 1, 15),
      isActive: false,
    ),
  ];

  /// Last updated a week after it was created.
  static Project _project(
    String id,
    String name,
    String? clientId,
    String colorHex,
    DateTime created, {
    bool isActive = true,
  }) => Project(
    id: id,
    name: name,
    clientId: clientId,
    colorHex: colorHex,
    createdAt: created,
    updatedAt: created.add(const Duration(days: 7)),
    isActive: isActive,
  );
}
