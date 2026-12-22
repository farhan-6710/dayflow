import 'package:dayflow/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A thin glowing thread that rises to the right along the bottom of a banner,
/// as on web (`BannerGlowLine`).
class BannerGlowLine extends StatelessWidget {
  const BannerGlowLine({super.key});

  static const double height = 34;

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: CustomPaint(
      size: Size(double.infinity, height),
      painter: _GlowLinePainter(),
    ),
  );
}

class _GlowLinePainter extends CustomPainter {
  const _GlowLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final (w, h) = (size.width, size.height);
    final thread = Path()
      ..moveTo(0, h * 0.94)
      ..cubicTo(w * 0.35, h, w * 0.7, h * 0.95, w, 0);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      // Fades in from the left, away from the words
      ..shader = LinearGradient(
        colors: [
          AppColors.brand.withValues(alpha: 0),
          AppColors.brand,
          AppColors.amber,
        ],
        stops: const [0.1, 0.6, 1],
      ).createShader(Offset.zero & size);
    canvas
      ..drawPath(
        thread,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..shader = paint.shader
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      )
      ..drawPath(thread, paint..strokeWidth = 1.4);
  }

  @override
  bool shouldRepaint(_GlowLinePainter old) => false;
}
