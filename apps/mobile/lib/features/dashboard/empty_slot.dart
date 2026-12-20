import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/surfaces.dart';
import 'package:dayflow/widgets/app_icon.dart';

/// What a card on Home shows when it has nothing: a dashed place where the
/// first row will sit, with an example. Tapping anywhere on it adds one.
class EmptySlot extends StatelessWidget {
  const EmptySlot({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  /// One of `AppIcons`.
  final String icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.sm,
        AppSpace.lg,
        AppSpace.md,
      ),
      child: Semantics(
        container: true,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.control),
          child: CustomPaint(
            painter: _DashedBorder(palette.brandText.withValues(alpha: 0.5)),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.md),
              child: Row(
                spacing: AppSpace.md,
                children: [
                  AppIcon(icon, size: 28, color: palette.mutedForeground),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.cardTitle.copyWith(
                            color: palette.foreground,
                          ),
                        ),
                        Text(
                          hint,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: palette.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: raisedDecoration(palette.brand, 11),
                    child: Icon(Icons.add_rounded, color: palette.onBrand),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Flutter has no dashed border, so this draws one with round corners.
class _DashedBorder extends CustomPainter {
  const _DashedBorder(this.color);

  static const _dash = 5.0;
  static const _gap = 4.0;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(AppRadius.control),
        ),
      );
    for (final line in outline.computeMetrics()) {
      for (var at = 0.0; at < line.length; at += _dash + _gap) {
        canvas.drawPath(line.extractPath(at, at + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => color != old.color;
}
