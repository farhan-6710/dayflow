import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/project.dart';

/// Dummy projects. Two are inactive and one is personal (no client), so the
/// filters and the "Personal" label have something to show.
abstract final class DummyProjects {
  static final all = [
    _project('p1', 'Testing site', 'c11', 0xFFB57EE5, DateTime(2026, 3, 2)),
    _project(
      'p2',
      'Eat Rite site upkeep',
      'c2',
      0xFF16A34A,
      DateTime(2026, 4, 11),
    ),
    _project(
      'p3',
      'Saptagiri hotel site',
      'c3',
      0xFFC2263C,
      DateTime(2026, 5, 6),
    ),
    _project(
      'p4',
      'Mantoor site upkeep',
      'c5',
      0xFFD99A0B,
      DateTime(2026, 5, 20),
    ),
    _project('p5', 'Infinity NYC site', 'c4', 0xFF7D7468, DateTime(2026, 6, 3)),
    _project(
      'p6',
      'Nick Roofing site',
      'c6',
      0xFF2F4A73,
      DateTime(2026, 6, 18),
    ),
    _project(
      'p7',
      'Yash Computers site',
      'c7',
      0xFF2F6FE0,
      DateTime(2026, 7, 1),
    ),
    _project(
      'p8',
      'Almo product catalogue',
      'c1',
      0xFFCF7A45,
      DateTime(2026, 7, 22),
    ),
    _project(
      'p9',
      'Green Leaf booking app',
      'c8',
      0xFF16A34A,
      DateTime(2026, 8, 5),
    ),
    _project(
      'p10',
      'Brightside brand refresh',
      'c9',
      0xFFB57EE5,
      DateTime(2026, 8, 30),
    ),
    _project(
      'p11',
      'Harbor newsletter',
      'c10',
      0xFF2F6FE0,
      DateTime(2026, 9, 12),
    ),
    _project(
      'p12',
      'Personal portfolio',
      null,
      0xFF7D7468,
      DateTime(2026, 9, 25),
    ),
    _project(
      'p13',
      'Saptagiri menu update',
      'c3',
      0xFFD99A0B,
      DateTime(2026, 10, 8),
    ),
    _project(
      'p14',
      'Old Eat Rite landing page',
      'c2',
      0xFFC2263C,
      DateTime(2026, 2, 1),
      isActive: false,
    ),
    _project(
      'p15',
      'Mantoor intranet pilot',
      'c5',
      0xFF2F4A73,
      DateTime(2026, 1, 15),
      isActive: false,
    ),
  ];

  /// Colours given to new projects in turn, from the same set as above.
  static const newColors = [
    Color(0xFFCF7A45),
    Color(0xFF16A34A),
    Color(0xFF2F6FE0),
    Color(0xFFB57EE5),
    Color(0xFFD99A0B),
  ];

  /// Last updated a week after it was created.
  static Project _project(
    String id,
    String name,
    String? clientId,
    int color,
    DateTime created, {
    bool isActive = true,
  }) => Project(
    id: id,
    name: name,
    clientId: clientId,
    color: Color(color),
    createdAt: created,
    updatedAt: created.add(const Duration(days: 7)),
    isActive: isActive,
  );
}
