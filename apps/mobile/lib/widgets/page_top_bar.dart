import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_theme.dart';
import 'package:dayflow/widgets/top_bar_content.dart';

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

  final String? title;
  final List<Widget> actions;

  /// Charcoal with light text, as one piece with the banner under it.
  final bool isOnBanner;

  /// A thin line at the bottom, while content is scrolled under the bar.
  final bool hasLine;

  @override
  Widget build(BuildContext context) {
    // Our own two themes: the fade can't mix in the one from `Theme.of`
    final isDark =
        isOnBanner || Theme.of(context).brightness == Brightness.dark;
    final theme = isDark ? AppTheme.dark : AppTheme.light;
    final palette = context.palette;
    final icons = isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: icons.copyWith(statusBarColor: Colors.transparent),
      child: AnimatedContainer(
        duration: _change,
        decoration: BoxDecoration(
          color: isOnBanner ? AppColors.banner : palette.background,
          border: Border(
            bottom: BorderSide(
              color: hasLine
                  ? palette.border
                  : isOnBanner
                  ? AppColors.banner
                  : palette.background,
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: AnimatedTheme(
            data: theme,
            duration: _change,
            child: TopBarContent(
              title: title,
              actions: actions,
              showTitle: !isOnBanner,
            ),
          ),
        ),
      ),
    );
  }
}
