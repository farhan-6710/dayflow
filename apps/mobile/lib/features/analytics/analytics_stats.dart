import 'package:dayflow/models/note.dart';
import 'package:dayflow/models/project.dart';
import 'package:dayflow/models/task.dart';

/// Task totals for the Analytics cards.
({int total, int completed, int rate}) taskTotals(List<Task> tasks) {
  final completed = tasks.where((t) => t.status == TaskStatus.done).length;
  final rate = tasks.isEmpty ? 0 : (completed * 100 / tasks.length).round();
  return (total: tasks.length, completed: completed, rate: rate);
}

/// How many tasks are in each status, in the order of [TaskStatus].
Map<TaskStatus, int> tasksByStatus(List<Task> tasks) => {
  for (final status in TaskStatus.values)
    status: tasks.where((task) => task.status == status).length,
};

/// Projects with at least one note and their note counts, most first.
List<(Project, int)> notesPerProject(List<Note> notes, List<Project> projects) {
  final counts = [
    for (final project in projects)
      (project, notes.where((note) => note.projectId == project.id).length),
  ].where((entry) => entry.$2 > 0).toList();
  return counts..sort((a, b) => b.$2.compareTo(a.$2));
}
