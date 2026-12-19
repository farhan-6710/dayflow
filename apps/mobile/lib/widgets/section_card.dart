import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';

/// The card every page is built from: a heading with a line that sums it up,
/// an optional button on the right, its content, and an optional text button at
/// the bottom.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.summary,
    this.trailing,
    this.bodyPadding = EdgeInsets.zero,
    required this.children,
    this.footer,
    this.onFooter,
  });

  /// For content without its own padding, such as form fields.
  static const formPadding = EdgeInsets.fromLTRB(
    AppSpace.lg,
    AppSpace.xs,
    AppSpace.lg,
    AppSpace.sm,
  );

  final String title;
  final String summary;

  /// Usually an `AppAddButton`.
  final Widget? trailing;
  final EdgeInsets bodyPadding;
  final List<Widget> children;

  /// Null shows no button.
  final String? footer;
  final VoidCallback? onFooter;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final footer = this.footer;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
          Padding(
            padding: bodyPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
          if (footer != null) ...[
            const Divider(),
            TextButton(
              onPressed: onFooter,
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(AppSizes.tapTarget),
                shape: const RoundedRectangleBorder(),
                foregroundColor: palette.foreground,
                textStyle: AppTextStyles.label,
              ),
              child: Text(footer),
            ),
          ] else
            const SizedBox(height: AppSpace.sm),
        ],
      ),
    );
  }
}
