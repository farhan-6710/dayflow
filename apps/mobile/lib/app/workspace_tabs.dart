import 'package:dayflow/app/app_tab.dart';
import 'package:material_ui/material_ui.dart';

/// Lets a page of the workspace open another tab, such as a link in Flowy's
/// answer. Only the workspace has it, so only the workspace shows Flowy.
class WorkspaceTabs extends InheritedWidget {
  const WorkspaceTabs({
    super.key,
    required this.current,
    required this.open,
    required super.child,
  });

  final AppTab current;
  final ValueChanged<AppTab> open;

  static WorkspaceTabs? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WorkspaceTabs>();

  @override
  bool updateShouldNotify(WorkspaceTabs old) => current != old.current;
}
