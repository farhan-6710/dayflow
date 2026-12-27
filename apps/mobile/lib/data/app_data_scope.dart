import 'package:dayflow/data/app_data.dart';
import 'package:material_ui/material_ui.dart';

/// Makes the [AppData] reachable from any widget: `AppDataScope.of(context)`.
class AppDataScope extends InheritedWidget {
  const AppDataScope({super.key, required this.data, required super.child});

  final AppData data;

  static AppData of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppDataScope>()!.data;

  // The AppData object never changes. Its queries tell their own listeners
  @override
  bool updateShouldNotify(AppDataScope oldWidget) => data != oldWidget.data;
}
