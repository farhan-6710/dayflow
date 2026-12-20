import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';

/// Three dots that rise one after the other, as on web.
class ThinkingDots extends StatefulWidget {
  const ThinkingDots({super.key});

  @override
  State<ThinkingDots> createState() => _ThinkingDotsState();
}

class _ThinkingDotsState extends State<ThinkingDots>
    with SingleTickerProviderStateMixin {
  late final _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.palette.brand.withValues(alpha: 0.7);
    final isStill = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      height: 20,
      child: AnimatedBuilder(
        animation: _wave,
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 5,
          children: [
            for (var dot = 0; dot < 3; dot++)
              Transform.translate(
                // Each dot is a third of the way behind the one before
                offset: Offset(
                  0,
                  isStill
                      ? 0
                      : -4 *
                            math.max(
                              0,
                              math.sin((_wave.value - dot / 6) * 2 * math.pi),
                            ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 7),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
