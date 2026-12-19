import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/brand_title.dart';

/// One page: a top bar, then one scrolling column of content.
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    this.title,
    this.actions = const [],
    this.onRefresh,
    required this.children,
  });

  static const double _maxWidth = 960;

  /// Null on the main pages, see [PageTopBar].
  final String? title;
  final List<Widget> actions;

  /// Pull down to reload.
  final RefreshCallback? onRefresh;
  final List<Widget> children;

  /// The space beside the content. On a tablet it grows, so the content stays
  /// readable instead of running edge to edge.
  static double sideOf(BuildContext context) {
    final spare = MediaQuery.sizeOf(context).width - _maxWidth;
    return spare > AppSpace.page * 2 ? spare / 2 : AppSpace.page;
  }

  @override
  Widget build(BuildContext context) {
    final onRefresh = this.onRefresh;
    final side = sideOf(context);
    final list = ListView(
      // Pull to refresh needs a list that scrolls even when it is short
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(side, AppSpace.sm, side, AppSpace.xxl),
      children: children,
    );
    final page = SafeArea(
      bottom: false,
      child: Column(
        children: [
          PageTopBar(title: title, actions: actions),
          Expanded(
            child: onRefresh == null
                ? list
                : RefreshIndicator(onRefresh: onRefresh, child: list),
          ),
        ],
      ),
    );
    // The main pages sit in the Scaffold of the app shell
    return title == null ? page : Scaffold(body: page);
  }
}

/// The bar on top: the brand and the menu on the main pages, or a back arrow
/// and the [title] on a page opened on top.
class PageTopBar extends StatelessWidget {
  const PageTopBar({super.key, this.title, this.actions = const []});

  final String? title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final side = PageScaffold.sideOf(context);
    // The buttons carry 8 of space themselves
    return Container(
      height: 56,
      padding: EdgeInsets.only(
        left: title == null ? side : side - AppSpace.sm,
        right: side - AppSpace.sm,
      ),
      child: Row(
        children: [
          if (title != null)
            AppIconButton(
              icon: Icons.arrow_back_rounded,
              label: 'Back',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          Expanded(
            child: title == null
                ? const BrandTitle()
                : Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.pageTitle.copyWith(
                      color: context.palette.foreground,
                    ),
                  ),
          ),
          ...actions,
          if (title == null)
            AppIconButton(
              icon: Icons.notes_rounded,
              size: 26,
              label: 'Open menu',
              onPressed: () => Scaffold.of(context).openEndDrawer(),
            ),
        ],
      ),
    );
  }
}
