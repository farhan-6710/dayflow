import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/client_activity.dart';
import 'package:dayflow/models/task.dart';
import 'package:dayflow/theme/app_palette.dart';

/// Status colours from DESIGN.md: to do / pending muted, in progress coral,
/// done green, missed red. Always shown beside a label, never on their own.
Color taskStatusColor(TaskStatus status, AppPalette palette) =>
    switch (status) {
      TaskStatus.todo => palette.mutedForeground,
      TaskStatus.inProgress => palette.chartAccent,
      TaskStatus.done => palette.success,
      TaskStatus.missed => palette.destructive,
    };

/// The same colours for client activities.
Color activityStatusColor(ActivityStatus status, AppPalette palette) =>
    switch (status) {
      ActivityStatus.pending => palette.mutedForeground,
      ActivityStatus.inProgress => palette.chartAccent,
      ActivityStatus.completed => palette.success,
    };
