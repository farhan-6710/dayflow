import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// The text in the middle of the dial. It shrinks to fit, because the dial
/// cannot grow.
class DayDialText extends StatelessWidget {
  const DayDialText({super.key, required this.value, required this.label});

  static const _width = 66.0;

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      width: _width,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            Text(
              value,
              textScaler: TextScaler.noScaling,
              style: AppTextStyles.pageTitle.copyWith(
                color: palette.foreground,
              ),
            ),
            Text(
              label,
              textScaler: TextScaler.noScaling,
              style: AppTextStyles.caption.copyWith(
                color: palette.mutedForeground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
