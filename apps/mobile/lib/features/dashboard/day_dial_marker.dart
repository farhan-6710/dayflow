import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/surfaces.dart';

/// The sun, or the moon at night, that goes round the dial.
class DayDialMarker extends StatelessWidget {
  const DayDialMarker({super.key, required this.hour});

  static const _size = 20.0;
  static const _sunFrom = 6;
  static const _moonFrom = 18;

  final int hour;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDay = hour >= _sunFrom && hour < _moonFrom;
    return Center(
      child: Container(
        width: _size,
        height: _size,
        decoration: raisedDecoration(palette.brand, _size / 2),
        child: Icon(
          isDay ? Icons.light_mode_rounded : Icons.nightlight_round,
          size: 12,
          color: palette.onBrand,
        ),
      ),
    );
  }
}
