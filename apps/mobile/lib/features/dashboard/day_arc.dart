import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// The day as an arc from midnight to midnight. The sun, or the moon at night,
/// sits where the day is now, above the hours that are left.
class DayArc extends StatelessWidget {
  const DayArc({super.key, required this.now});

  static const _size = Size(132, 78);
  static const _iconSize = 22.0;
  static const _sunFrom = 6;
  static const _moonFrom = 18;

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final passed = (now.hour * 60 + now.minute) / (24 * 60);
    final isDay = now.hour >= _sunFrom && now.hour < _moonFrom;
    final center = Offset(_size.width / 2, _size.height - _iconSize / 2);
    final radius = _size.width / 2 - _iconSize / 2;
    final angle = math.pi * (1 + passed);
    final spot = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: _size,
        child: CustomPaint(
          painter: _ArcPainter(
            center: center,
            radius: radius,
            passed: passed,
            track: palette.foreground.withValues(alpha: 0.16),
            accent: palette.chartAccent,
          ),
          child: Stack(
            children: [
              Positioned(
                left: spot.dx - _iconSize / 2,
                top: spot.dy - _iconSize / 2,
                child: CircleAvatar(
                  radius: _iconSize / 2,
                  backgroundColor: palette.chartAccent,
                  child: Icon(
                    isDay ? Icons.light_mode_rounded : Icons.nightlight_round,
                    size: 13,
                    color: Colors.white,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Text(
                  '${24 - now.hour}h left today',
                  textScaler: TextScaler.noScaling,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: palette.foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The full arc, and the part of the day that has passed in coral.
class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.center,
    required this.radius,
    required this.passed,
    required this.track,
    required this.accent,
  });

  final Offset center;
  final double radius;
  final double passed;
  final Color track;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    canvas
      ..drawArc(rect, math.pi, math.pi, false, line..color = track)
      ..drawArc(rect, math.pi, math.pi * passed, false, line..color = accent);
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.passed != passed || old.accent != accent;
}
