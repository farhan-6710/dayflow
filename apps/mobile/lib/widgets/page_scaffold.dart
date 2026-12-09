import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/brand_title.dart';

/// One page: a top bar (menu or back icon, title, actions), then one
/// scrolling column of content. Tab pages sit in the shell, whose Scaffold
/// owns the drawer; pages opened on top use [DetailScaffold].
class PageScaffold extends StatelessWidget {
  const PageScaffold({
    super.key,
    this.showBack = false,
    this.title,
    this.center,
    this.actions = const [],
    this.onRefresh,
    required this.children,
  });

  /// A back arrow instead of the menu icon, for pages opened on top.
  final bool showBack;
  final String? title;

  /// Shown in the top bar instead of the brand (Home can pass a custom widget).
  final Widget? center;
  final List<Widget> actions;

  /// Pull down to reload, on pages whose data comes from Supabase.
  final RefreshCallback? onRefresh;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      // Pull to refresh needs a list that scrolls even when it is short.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.sm,
        AppSpace.page,
        AppSpace.xxl,
      ),
      children: children,
    );
    final refresh = onRefresh;
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
              child: Row(
                children: [
                  if (showBack)
                    AppIconButton(
                      icon: Icons.arrow_back_rounded,
                      label: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                    )
                  else
                    AppIconButton(
                      icon: Icons.notes_rounded,
                      size: 28,
                      label: 'Open menu',
                      onPressed: () => Scaffold.of(context).openDrawer(),
                    ),
                  const SizedBox(width: AppSpace.xs),
                  Expanded(
                    child: showBack
                        ? Text(
                            title ?? '',
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.pageTitle.copyWith(
                              color: context.palette.foreground,
                            ),
                          )
                        : Align(
                            alignment: Alignment.centerLeft,
                            child: center ?? const BrandTitle(),
                          ),
                  ),
                  ...actions,
                ],
              ),
            ),
          ),
          Expanded(
            child: refresh == null
                ? list
                : RefreshIndicator(onRefresh: refresh, child: list),
          ),
        ],
      ),
    );
  }
}
