import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/menus/app_dropdown.dart';
import 'package:material_ui/material_ui.dart';

/// Three dots that open a menu. The value of each row is what it runs.
class AppMenuButton extends StatelessWidget {
  const AppMenuButton({
    super.key,
    required this.label,
    required this.rows,
    this.color,
  });

  /// For screen readers.
  final String label;
  final List<Widget> rows;
  final Color? color;

  Future<void> _open(BuildContext context) async {
    final action = await showAppDropdown<VoidCallback>(context, rows: rows);
    // The row may be gone by now
    if (context.mounted) action?.call();
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    padding: EdgeInsets.zero,
    icon: Icon(
      Icons.more_vert_rounded,
      size: 22,
      color: color ?? context.palette.foreground,
    ),
    onPressed: () => _open(context),
  );
}
