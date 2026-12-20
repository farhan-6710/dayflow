import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/day_dial_marker.dart';
import 'package:dayflow/features/dashboard/day_dial_painter.dart';
import 'package:dayflow/features/dashboard/day_dial_text.dart';
import 'package:dayflow/features/dashboard/home_queries.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/utils/time_text.dart';

/// The day as a 24-hour watch dial, with a dot for everything still to come.
/// Tapping it turns the middle: the time left, the day so far, what is to come.
class DayDial extends StatefulWidget {
  const DayDial({super.key, required this.now});

  final DateTime now;

  @override
  State<DayDial> createState() => _DayDialState();
}

class _DayDialState extends State<DayDial> {
  static const _size = 124.0;
  static const _dayMinutes = 24 * 60;
  int _view = 0;

  void _turn() {
    HapticFeedback.selectionClick();
    setState(() => _view++);
  }

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final palette = context.palette;
    final now = widget.now;
    final minutes = now.hour * 60 + now.minute;
    final isStill = MediaQuery.disableAnimationsOf(context);
    return ListenableBuilder(
      listenable: Listenable.merge([data.tasks, data.reminders]),
      builder: (context, _) {
        final coming = comingToday(
          data.tasks.data ?? const [],
          data.reminders.data ?? const [],
          now,
        );
        final views = [
          (TimeText.span(_dayMinutes - minutes), 'left today'),
          ('${minutes * 100 ~/ _dayMinutes}%', 'of today'),
          ('${coming.length}', 'to come'),
        ];
        final (value, label) = views[_view % views.length];
        return Semantics(
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _turn,
            child: SizedBox.square(
              dimension: _size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // A new key sweeps the dial again on every tap
                  TweenAnimationBuilder(
                    key: ValueKey(_view),
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: Duration(milliseconds: isStill ? 0 : 900),
                    curve: Curves.easeOutCubic,
                    builder: (context, sweep, marker) {
                      final passed = minutes / _dayMinutes * sweep;
                      final angle = DayDialPainter.angleOf(passed);
                      return CustomPaint(
                        size: const Size.square(_size),
                        painter: DayDialPainter(
                          passed: passed,
                          dots: [
                            for (final item in coming)
                              item.minutes / _dayMinutes,
                          ],
                          track: palette.foreground.withValues(alpha: 0.24),
                          brand: palette.brand,
                        ),
                        child: SizedBox.square(
                          dimension: _size,
                          child: Transform.translate(
                            offset:
                                Offset(math.cos(angle), math.sin(angle)) *
                                DayDialPainter.markerRadius,
                            child: marker,
                          ),
                        ),
                      );
                    },
                    child: DayDialMarker(hour: now.hour),
                  ),
                  AnimatedSwitcher(
                    duration: Duration(milliseconds: isStill ? 0 : 250),
                    child: DayDialText(
                      key: ValueKey(_view),
                      value: value,
                      label: label,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
