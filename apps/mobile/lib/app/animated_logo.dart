import 'dart:math' as math;

import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// The logo on the shutters, with the times of the web's opening animation: it springs in
/// turning, a line runs across, and an orange ring closes around it like a day.
class AnimatedLogo extends StatelessWidget {
  const AnimatedLogo({super.key, required this.time});

  static const _all = 1800;
  static const _size = 208.0;
  static const _logoSize = 112.0;

  final Animation<double> time;

  /// How far the step between two moments is, in milliseconds.
  double _step(int from, int to, [Curve curve = Curves.linear]) =>
      Interval(from / _all, to / _all, curve: curve).transform(time.value);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enter = _step(0, 500, Curves.easeOutBack);
    final leave = 1 - _step(1000, 1300, Curves.easeIn);
    return Stack(
      alignment: Alignment.center,
      children: [
        Opacity(
          opacity: 1 - _step(1000, 1200),
          child: FractionallySizedBox(
            widthFactor: _step(350, 850, Curves.easeInOut),
            child: Container(height: 2, color: palette.foreground),
          ),
        ),
        Opacity(
          opacity: _step(0, 400) * leave,
          child: Transform.rotate(
            angle: (enter - 1) * 25 * math.pi / 180,
            child: Transform.scale(
              scale: enter * leave,
              child: CustomPaint(
                foregroundPainter: _RingPainter(
                  closed: _step(250, 950, Curves.easeInOutCubic),
                ),
                child: Container(
                  width: _size,
                  height: _size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.background,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.foreground, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: palette.foreground.withValues(alpha: 0.18),
                        blurRadius: 60,
                      ),
                    ],
                  ),
                  child: Image.asset(
                    AppAssets.logoFor(Theme.of(context).brightness),
                    width: _logoSize,
                    height: _logoSize,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.closed});

  static const _inset = 10.0;

  final double closed;

  @override
  void paint(Canvas canvas, Size size) {
    final box = (Offset.zero & size).deflate(_inset);
    canvas.drawArc(
      box,
      -math.pi / 2,
      2 * math.pi * closed,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..shader = brandGradient.createShader(box),
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => closed != old.closed;
}
