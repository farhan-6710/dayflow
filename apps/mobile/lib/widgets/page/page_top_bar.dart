import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/page/banner_waves.dart';
import 'package:dayflow/widgets/page/top_bar_content.dart';
import 'package:material_ui/material_ui.dart';

/// The bar on top: the brand and the menu on the main pages, or a back arrow
/// and the [title] on a page opened on top. A banner shows the title itself,
/// so the bar shows it once the banner has scrolled away.
class PageTopBar extends StatelessWidget {
  const PageTopBar({
    super.key,
    this.title,
    this.actions = const [],
    required this.isOnBanner,
    required this.hasLine,
  });

  static const _change = Duration(milliseconds: 200);

  /// Below the status bar, with the line.
  static const double height = TopBarContent.height + 1;

  final String? title;
  final List<Widget> actions;

  /// Shows the waves, as one piece with the banner under it.
  final bool isOnBanner;

  /// A thin line at the bottom, while content is scrolled under the bar.
  final bool hasLine;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Animates the place, not the colours: a page off screen has its
    // animations paused, and would show a colour animation from before a
    // theme change for a frame
    return TweenAnimationBuilder<double>(
      tween: Tween(end: isOnBanner ? 1 : 0),
      duration: _change,
      builder: (context, onBanner, child) {
        final color = Color.lerp(palette.background, palette.card, onBanner)!;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            border: Border(
              bottom: BorderSide(color: hasLine ? palette.border : color),
            ),
          ),
          child: child,
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // One more pixel, so no gap shows above the banner
          Positioned.fill(
            bottom: -2,
            child: BannerWaves(isVisible: isOnBanner),
          ),
          SafeArea(
            bottom: false,
            child: TopBarContent(
              title: title,
              actions: actions,
              isOnBanner: isOnBanner,
            ),
          ),
        ],
      ),
    );
  }
}
