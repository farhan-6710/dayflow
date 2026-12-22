import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Faint waves behind the top of a page and of the menu, just visible on
/// its colour. They start behind the status bar and fill the box they
/// are in. The bar and the banner each show their own part of them.
class BannerWaves extends StatelessWidget {
  const BannerWaves({super.key, this.from = 0, this.isVisible = true});

  static const double _height = 170;

  /// How far below the status bar's top edge this box starts.
  final double from;

  /// Fades out once the banner has scrolled away.
  final bool isVisible;

  /// Read from the screen, because a page may have used the padding up.
  static double statusBarOf(BuildContext context) =>
      MediaQueryData.fromView(View.of(context)).padding.top;

  @override
  Widget build(BuildContext context) {
    final height = statusBarOf(context) + _height;
    return AnimatedOpacity(
      opacity: isVisible ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: height,
          maxHeight: height,
          child: Transform.translate(
            offset: Offset(0, -from),
            child: SvgPicture.asset(
              AppAssets.bannerWaves,
              fit: BoxFit.fill,
              colorFilter: ColorFilter.mode(
                context.palette.foreground,
                BlendMode.srcIn,
              ),
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
