import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';

/// Makes one [AppData] reachable from any widget below it: `AppDataScope.of(context)`.
/// Widgets listen to the single store they show, so only they rebuild.
class AppDataScope extends InheritedWidget {
  const AppDataScope({super.key, required this.data, required super.child});

  final AppData data;

  static AppData of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppDataScope>()!.data;

  // The AppData object never changes; its stores notify their own listeners.
  @override
  bool updateShouldNotify(AppDataScope oldWidget) => data != oldWidget.data;
}
