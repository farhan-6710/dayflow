import 'package:flutter/widgets.dart' show IconData;

import 'package:dayflow/models/has_id.dart';

/// A daily reminder card.
class Reminder implements HasId {
  const Reminder({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.icon,
    required this.days,
    this.iconTurns = 0,
  });

  @override
  final String id;
  final String title;
  final String description;

  /// When it fires, as display text ("7:00 AM"), like `reminder_time`.
  final String time;
  final IconData icon;

  /// Rotates the icon: the Material dumbbell is diagonal, and the reference's is level.
  final double iconTurns;

  /// Which days repeat, Monday first (seven values).
  final List<bool> days;
}
