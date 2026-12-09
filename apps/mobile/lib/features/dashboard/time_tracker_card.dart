import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_section_header.dart';

/// A stopwatch: Start, Pause and Reset. It keeps counting while other tabs
/// are open, and stops when the app closes (nothing is saved).
class TimeTrackerCard extends StatefulWidget {
  const TimeTrackerCard({super.key});

  @override
  State<TimeTrackerCard> createState() => _TimeTrackerCardState();
}

class _TimeTrackerCardState extends State<TimeTrackerCard> {
  final _watch = Stopwatch();
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      if (_watch.isRunning) {
        _watch.stop();
        _ticker?.cancel();
      } else {
        _watch.start();
        // Redraws the time once a second while running.
        _ticker = Timer.periodic(
          const Duration(seconds: 1),
          (_) => setState(() {}),
        );
      }
    });
  }

  void _reset() => setState(() {
    _watch
      ..stop()
      ..reset();
    _ticker?.cancel();
  });

  String get _display {
    final elapsed = _watch.elapsed;
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(elapsed.inHours)}:${two(elapsed.inMinutes % 60)}:'
        '${two(elapsed.inSeconds % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final running = _watch.isRunning;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSectionHeader(title: 'Time tracker'),
          const SizedBox(height: AppSpace.md),
          Text(
            _display,
            style: AppTextStyles.greeting.copyWith(
              fontSize: 34,
              color: palette.foreground,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          Row(
            spacing: AppSpace.sm,
            children: [
              FilledButton.icon(
                onPressed: _toggle,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.tapTarget),
                ),
                icon: Icon(
                  running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(running ? 'Pause' : 'Start'),
              ),
              OutlinedButton.icon(
                // Nothing to reset until the watch has counted something.
                onPressed: _watch.elapsed == Duration.zero ? null : _reset,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, AppSizes.tapTarget),
                ),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Reset'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
