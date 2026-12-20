import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_tab.dart';

/// Lets a page of the workspace open another tab, such as a link in Flowy's
/// answer. Only the workspace has it, so only the workspace shows Flowy.
class ShellTabs extends InheritedWidget {
  const ShellTabs({
    super.key,
    required this.current,
    required this.open,
    required super.child,
  });

  final AppTab current;
  final ValueChanged<AppTab> open;

  static ShellTabs? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShellTabs>();

  @override
  bool updateShouldNotify(ShellTabs old) => current != old.current;
}
