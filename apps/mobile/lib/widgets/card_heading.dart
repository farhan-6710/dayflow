import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/card_art.dart';

/// The top of a `SectionCard`: the title, a line that sums the card up, an
/// optional button on the right, and an optional drawing behind them.
class CardHeading extends StatelessWidget {
  const CardHeading({
    super.key,
    required this.title,
    required this.summary,
    this.art,
    this.trailing,
  });

  static const double _artWidth = 180;

  final String title;
  final String summary;
  final String? art;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final art = this.art;
    return Stack(
      children: [
        if (art != null)
          Positioned(
            top: 0,
            right: 0,
            bottom: 0,
            width: _artWidth,
            child: CardArt(art),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.sm,
            AppSpace.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.pageTitle.copyWith(
                        color: palette.foreground,
                      ),
                    ),
                    Text(
                      summary,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: palette.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ],
    );
  }
}
