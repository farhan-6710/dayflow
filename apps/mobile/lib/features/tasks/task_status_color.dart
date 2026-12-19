import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_palette.dart';

/// The colour of a task's status, for its chip and its dot in the calendar.
Color taskStatusColor(TaskStatus status, AppPalette palette) =>
    switch (status) {
      TaskStatus.todo => palette.mutedForeground,
      TaskStatus.inProgress => palette.chartAccent,
      TaskStatus.done => palette.success,
      TaskStatus.missed => palette.destructive,
    };
