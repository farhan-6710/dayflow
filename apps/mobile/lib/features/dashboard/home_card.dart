import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_card.dart';
import 'package:dayflow/widgets/app_icon_button.dart';

/// A card on Home: a heading with a line that sums it up, `+` on the right,
/// its rows, and a text button at the bottom.
class HomeCard extends StatelessWidget {
  const HomeCard({
    super.key,
    required this.title,
    required this.summary,
    required this.addLabel,
    required this.onAdd,
    required this.children,
    this.footer,
    this.onFooter,
  });

  final String title;
  final String summary;

  /// What `+` adds, for screen readers.
  final String addLabel;
  final VoidCallback onAdd;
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
                AppAddButton(label: addLabel, onPressed: onAdd),
              ],
            ),
          ),
          ...children,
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

/// A quiet line in a [HomeCard] that has no rows to show.
class HomeCardEmpty extends StatelessWidget {
  const HomeCardEmpty(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpace.lg),
    child: Text(
      text,
      style: AppTextStyles.label.copyWith(
        color: context.palette.mutedForeground,
      ),
    ),
  );
}
