import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';

/// A soft blinking bar at the end of text that is still typing.
class TypingCaret extends StatefulWidget {
  const TypingCaret({super.key});

  @override
  State<TypingCaret> createState() => _TypingCaretState();
}

class _TypingCaretState extends State<TypingCaret>
    with SingleTickerProviderStateMixin {
  late final _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 2),
    child: FadeTransition(
      opacity: Tween(begin: 1.0, end: 0.2).animate(_blink),
      child: Container(
        width: 2,
        height: 16,
        decoration: BoxDecoration(
          color: context.palette.brand,
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    ),
  );
}
