import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/page_top_bar.dart';
import 'package:dayflow/widgets/tab_reveal.dart';

/// One page: a fixed top bar, an optional banner, then the content. On the
/// banner the bar has its colour too. Once the banner has scrolled away, the bar
/// takes the colour of the page and gets a line under it.
class PageScaffold extends StatefulWidget {
  const PageScaffold({
    super.key,
    this.title,
    this.actions = const [],
    this.onRefresh,
    this.banner,
    required this.children,
  });

  static const double _maxWidth = 960;

  /// Null on the main pages, see [PageTopBar].
  final String? title;
  final List<Widget> actions;

  /// Pull down to reload.
  final RefreshCallback? onRefresh;

  /// A `PageBanner` at the top of the content.
  final Widget? banner;
  final List<Widget> children;

  /// The space beside the content. On a tablet it grows, so the content stays
  /// readable instead of running edge to edge.
  static double sideOf(BuildContext context) {
    final spare = MediaQuery.sizeOf(context).width - _maxWidth;
    return spare > AppSpace.page * 2 ? spare / 2 : AppSpace.page;
  }

  @override
  State<PageScaffold> createState() => _PageScaffoldState();
}

class _PageScaffoldState extends State<PageScaffold> {
  final _bannerKey = GlobalKey();
  bool _isScrolled = false;

  /// Whether the content has passed under the bar: the whole banner, or the
  /// first pixel on a page without one.
  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0) return false;
    final banner = _bannerKey.currentContext?.size?.height;
    final limit = banner ?? 0;
    final isScrolled = notification.metrics.pixels > limit;
    if (isScrolled != _isScrolled) setState(() => _isScrolled = isScrolled);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final banner = widget.banner;
    final onRefresh = widget.onRefresh;
    final side = PageScaffold.sideOf(context);
    final list = ListView(
      // Pull to refresh needs a list that scrolls even when it is short
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        if (banner != null) KeyedSubtree(key: _bannerKey, child: banner),
        SafeArea(
          top: false,
          bottom: widget.title != null,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              side,
              banner == null ? AppSpace.sm : AppSpace.lg,
              side,
              AppSpace.xxl,
            ),
            child: TabReveal(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: widget.children,
              ),
            ),
          ),
        ),
      ],
    );
    final page = Column(
      children: [
        PageTopBar(
          title: widget.title,
          actions: widget.actions,
          isOnBanner: banner != null && !_isScrolled,
          hasLine: _isScrolled,
        ),
        Expanded(
          // A short page doesn't clip by itself, and the banner's shadow
          // would then fall over the bar
          child: ClipRect(
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: onRefresh == null
                  ? list
                  : RefreshIndicator(
                      color: context.palette.brand,
                      onRefresh: onRefresh,
                      child: list,
                    ),
            ),
          ),
        ),
      ],
    );
    // The main pages sit in the Scaffold of the app shell
    return widget.title == null ? page : Scaffold(body: page);
  }
}
