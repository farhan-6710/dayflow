import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/surfaces.dart';
import 'package:dayflow/widgets/page/banner_waves.dart';
import 'package:dayflow/widgets/page/banner_glow_line.dart';
import 'package:dayflow/widgets/page/page_scaffold.dart';
import 'package:dayflow/widgets/page/page_top_bar.dart';
import 'package:dayflow/widgets/tabs/tab_fade_in.dart';
import 'package:material_ui/material_ui.dart';

/// The top of a page, one piece with the bar above it: the colour of a card
/// with waves and a glowing thread in it, and a thin border with round corners
/// at the bottom.
class PageBanner extends StatelessWidget {
  const PageBanner({super.key, this.isBelowBar = true, required this.child});

  /// False on Sign in, which has no bar.
  final bool isBelowBar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final side = PageScaffold.sideOf(context);
    final palette = context.palette;
    final bar = isBelowBar ? PageTopBar.height : 0.0;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.card,
        boxShadow: cardShadow(palette),
        border: Border(bottom: BorderSide(color: palette.border)),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.banner),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: BannerWaves(from: BannerWaves.statusBarOf(context) + bar),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: BannerGlowLine(),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(side, AppSpace.sm, side, AppSpace.lg),
            child: SafeArea(
              top: false,
              bottom: false,
              child: Material(
                type: MaterialType.transparency,
                child: TabFadeIn(child: child),
              ),
            ),
          ),
        ],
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
                  color: palette.foreground.withValues(alpha: 0.85),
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
