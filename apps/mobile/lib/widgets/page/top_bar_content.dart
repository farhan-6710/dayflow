import 'package:dayflow/app/workspace_tabs.dart';
import 'package:dayflow/features/assistant/assistant_button.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_icon_button.dart';
import 'package:dayflow/widgets/page/brand_title.dart';
import 'package:dayflow/widgets/page/page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

/// What the top bar holds: the brand or a back arrow and the title, the page's
/// actions, and the menu on the main pages.
class TopBarContent extends StatelessWidget {
  const TopBarContent({
    super.key,
    required this.title,
    required this.actions,
    required this.isOnBanner,
  });

  static const double height = 56;

  final String? title;
  final List<Widget> actions;

  /// The banner shows the title then.
  final bool isOnBanner;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final side = PageScaffold.sideOf(context);
    // The buttons carry 8 of space themselves
    return Container(
      height: height,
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
                    isOnBanner ? '' : title,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.pageTitle.copyWith(
                      color: context.palette.foreground,
                    ),
                  ),
          ),
          ...actions,
          // Flowy belongs to the workspace, whose pages have no title
          if (title == null && WorkspaceTabs.of(context) != null)
            const AssistantButton(),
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
