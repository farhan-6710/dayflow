import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_colors.dart';

/// The lines of the day's dial, one for every 20 minutes: orange to amber once passed,
/// longer from 6 to 18. Inside them a dot for everything still to come.
class DayDialPainter extends CustomPainter {
  const DayDialPainter({
    required this.passed,
    required this.dots,
    required this.track,
    required this.brand,
  });

  static const _lines = 72;
  static const _outer = 52.0;
  static const _dotsRadius = 39.0;

  /// Where the sun or the moon goes round: the middle of the lines.
  static const markerRadius = 48.0;

  /// How much of the day has passed, and when things come, from 0 to 1.
  final double passed;
  final List<double> dots;
  final Color track;
  final Color brand;

  /// The day starts on top, where a clock has its 12, and goes clockwise.
  static double angleOf(double part) => math.pi * (2 * part - 0.5);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    Offset at(double part, double radius) {
      final angle = angleOf(part);
      return center + Offset(math.cos(angle), math.sin(angle)) * radius;
    }

    final line = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6;
    for (var i = 0; i < _lines; i++) {
      final part = i / _lines;
      final isDay = part >= 0.25 && part <= 0.75;
      canvas.drawLine(
        at(part, _outer),
        at(part, _outer - (isDay ? 8 : 4)),
        line
          ..color = part <= passed
              ? Color.lerp(
                  brand,
                  AppColors.amber,
                  part / math.max(passed, 0.01),
                )!
              : track,
      );
    }
    for (final dot in dots) {
      canvas.drawCircle(at(dot, _dotsRadius), 2, Paint()..color = brand);
    }
  }

  // The dots are a new list on every build, so it always draws again
  @override
  bool shouldRepaint(DayDialPainter old) => true;
}
