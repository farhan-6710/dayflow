import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Flowy's mark, as on web (`AssistantMark`): a day's ring with a running arc,
/// and a wave across the middle. The arc goes round while Flowy works.
class AssistantMark extends StatefulWidget {
  const AssistantMark({
    super.key,
    this.size = 24,
    required this.color,
    this.isActive = false,
  });

  final double size;
  final Color color;
  final bool isActive;

  @override
  State<AssistantMark> createState() => _AssistantMarkState();
}

class _AssistantMarkState extends State<AssistantMark>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(AssistantMark old) {
    super.didUpdateWidget(old);
    _follow();
  }

  /// Turns while active, unless the phone asks for less motion.
  void _follow() {
    if (widget.isActive && !MediaQuery.disableAnimationsOf(context)) {
      if (!_turn.isAnimating) _turn.repeat();
    } else {
      _turn.reset();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(widget.size),
    painter: _MarkPainter(widget.color, _turn),
  );
}

/// Draws the mark on a 24 grid, like the web's SVG.
class _MarkPainter extends CustomPainter {
  _MarkPainter(this.color, this.turn) : super(repaint: turn);

  final Color color;
  final Animation<double> turn;

  static final _wave = Path()
    ..moveTo(6, 13.4)
    ..cubicTo(7.3, 13.4, 7.8, 10, 9.4, 10)
    ..cubicTo(11, 10, 11.5, 15, 13.2, 15)
    ..cubicTo(14.9, 15, 15.3, 11.6, 16.6, 11.6);

  @override
  void paint(Canvas canvas, Size size) {
    Paint line(double width, [double alpha = 1]) => Paint()
      ..color = color.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.scale(size.width / 24);
    const center = Offset(12, 12);
    canvas.drawCircle(center, 10, line(1.4, 0.3));
    canvas
      ..save()
      ..translate(12, 12)
      ..rotate(turn.value * 2 * math.pi)
      ..translate(-12, -12)
      ..drawArc(
        Rect.fromCircle(center: center, radius: 10),
        -math.pi / 2,
        math.pi / 2,
        false,
        line(1.6),
      )
      ..drawCircle(const Offset(22, 12), 1.5, Paint()..color = color)
      ..restore()
      ..drawPath(_wave, line(1.6));
  }

  @override
  bool shouldRepaint(_MarkPainter old) => color != old.color;
}
