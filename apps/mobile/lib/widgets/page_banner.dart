import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/app_theme.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// The charcoal top of a page, one piece with the bar above it. It is dark in
/// both themes, so everything inside uses the dark one.
class PageBanner extends StatelessWidget {
  const PageBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final side = PageScaffold.sideOf(context);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.banner,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.banner),
        ),
      ),
      padding: EdgeInsets.fromLTRB(side, AppSpace.sm, side, AppSpace.lg),
      child: SafeArea(
        top: false,
        bottom: false,
        child: Theme(
          data: AppTheme.dark,
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );
  }
}

/// The usual content of a [PageBanner]: a large title, a line that sums the
/// page up, and something on the right.
class BannerTitle extends StatelessWidget {
  const BannerTitle({
    super.key,
    required this.title,
    required this.summary,
    this.trailing,
  });

  final String title;
  final String summary;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      spacing: AppSpace.md,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                title,
                style: AppTextStyles.bannerTitle.copyWith(
                  color: palette.foreground,
                ),
              ),
              Text(
                summary,
                style: AppTextStyles.label.copyWith(
                  color: palette.foreground.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
