import 'package:material_ui/material_ui.dart';

/// A green dot with a soft ring that keeps widening: Flowy is there.
class OnlineDot extends StatefulWidget {
  const OnlineDot({super.key, required this.color});

  final Color color;

  @override
  State<OnlineDot> createState() => _OnlineDotState();
}

class _OnlineDotState extends State<OnlineDot>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = DecoratedBox(
      decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      child: const SizedBox.square(dimension: 7),
    );
    if (MediaQuery.disableAnimationsOf(context)) return dot;
    return Stack(
      alignment: Alignment.center,
      children: [
        ScaleTransition(
          scale: Tween(begin: 1.0, end: 2.4).animate(_pulse),
          child: FadeTransition(
            opacity: Tween(begin: 0.5, end: 0.0).animate(_pulse),
            child: dot,
          ),
        ),
        dot,
      ],
    );
  }
}
