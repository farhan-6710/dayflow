import 'package:dayflow/data/portal_store.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_motion.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// The choice between Workspace and Client portal. The pill slides to the chosen
/// one, as the date filters do on web.
class PillSwitch extends StatelessWidget {
  const PillSwitch({super.key, required this.selected, required this.onSelect});

  final AppPortal selected;
  final ValueChanged<AppPortal> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: AppSizes.tapTarget,
      padding: const EdgeInsets.all(AppSpace.xs),
      decoration: BoxDecoration(
        color: palette.field,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: palette.border),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: AppMotion.slideOf(context),
            curve: AppMotion.slideCurve,
            alignment: selected == AppPortal.workspace
                ? Alignment.centerLeft
                : Alignment.centerRight,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: raisedDecoration(
                  palette.primary,
                  AppRadius.control,
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final portal in AppPortal.values)
                Expanded(child: _choice(context, portal)),
            ],
          ),
        ],
      ),
    );
  }

  /// One of the two choices, on top of the pill.
  Widget _choice(BuildContext context, AppPortal portal) {
    final palette = context.palette;
    final isSelected = portal == selected;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelect(portal),
        child: Center(
          child: AnimatedDefaultTextStyle(
            duration: AppMotion.slideOf(context),
            style: AppTextStyles.label.copyWith(
              color: isSelected
                  ? palette.primaryForeground
                  : palette.foreground,
            ),
            child: Text(
              portal.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
