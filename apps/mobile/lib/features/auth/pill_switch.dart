import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_motion.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/surfaces.dart';
import 'package:material_ui/material_ui.dart';

/// A choice between two [options], each a value and its label. The pill slides to
/// the chosen one, as the date filters do on web.
class PillSwitch<T> extends StatelessWidget {
  const PillSwitch({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final duration = AppMotion.slideOf(context);
    final (first, _) = options.first;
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
            duration: duration,
            curve: AppMotion.slideCurve,
            alignment: selected == first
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
              for (final (option, label) in options)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: option == selected,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelect(option),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: duration,
                          style: AppTextStyles.label.copyWith(
                            color: option == selected
                                ? palette.primaryForeground
                                : palette.foreground,
                          ),
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
