import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/toast/toast_card.dart' show ToastKind;
import 'package:material_ui/material_ui.dart';

/// The round icon on the left of a toast.
class ToastIcon extends StatelessWidget {
  const ToastIcon({super.key, required this.kind});

  final ToastKind kind;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (fill, ink, icon) = switch (kind) {
      ToastKind.loading => (palette.brandSoft, palette.brandText, null),
      ToastKind.done => (
        palette.success.withValues(alpha: 0.16),
        palette.successText,
        Icons.check_rounded,
      ),
      ToastKind.failed => (
        palette.destructive.withValues(alpha: 0.14),
        palette.destructive,
        Icons.priority_high_rounded,
      ),
      ToastKind.info => (
        palette.muted,
        palette.foreground,
        Icons.info_outline_rounded,
      ),
    };
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
      child: icon == null
          ? SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2.2, color: ink),
            )
          : Icon(icon, size: 19, color: ink),
    );
  }
}
