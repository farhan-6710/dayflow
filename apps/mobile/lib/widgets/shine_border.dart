import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';

/// The edge of a card: a thin line that catches a little light at the top left
/// and the bottom right, as on web (`card-shine`).
class ShineBorder extends StatelessWidget {
  const ShineBorder({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _ShinePainter(
      line: context.palette.border,
      shine: context.palette.shine,
    ),
    child: child,
  );
}

class _ShinePainter extends CustomPainter {
  const _ShinePainter({required this.line, required this.shine});

  /// How far the light reaches from its corner.
  static const _reach = 130.0;

  final Color line;
  final Color shine;

  @override
  void paint(Canvas canvas, Size size) {
    final edge = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(0.5),
      const Radius.circular(AppRadius.card),
    );
    final paint = Paint()..style = PaintingStyle.stroke;
    canvas.drawRRect(edge, paint..color = line);

    void light(Offset corner, double strength) {
      final color = shine.withValues(alpha: shine.a * strength);
      paint.shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: corner, radius: _reach));
      canvas.drawRRect(edge, paint);
    }

    light(Offset.zero, 1);
    light(size.bottomRight(Offset.zero), 0.5);
  }

  @override
  bool shouldRepaint(_ShinePainter old) =>
      line != old.line || shine != old.shine;
}
