import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// The seven repeat days, Monday first. Filled means the reminder repeats that day.
/// With [onChanged] each chip toggles its day (in the reminder form).
class WeekdayChips extends StatelessWidget {
  const WeekdayChips({super.key, required this.days, this.onChanged});

  /// Which days repeat, Monday first.
  final List<bool> days;
  final ValueChanged<List<bool>>? onChanged;

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  void _toggle(int index) => onChanged?.call([
    for (final (i, on) in days.indexed) i == index ? !on : on,
  ]);

  @override
  Widget build(BuildContext context) {
    final editable = onChanged != null;
    // Tappable chips carry their own padding to reach a 44 tap area.
    final wrap = Wrap(
      spacing: editable ? 0 : 7,
      runSpacing: editable ? 0 : 6,
      children: [
        for (final (index, on) in days.indexed)
          _DayChip(
            letter: _letters[index],
            name: _names[index],
            on: on,
            onTap: editable ? () => _toggle(index) : null,
          ),
      ],
    );
    if (editable) return wrap;
    return Semantics(
      label: 'Repeats on ${days.where((on) => on).length} days a week',
      excludeSemantics: true,
      child: wrap,
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.letter,
    required this.name,
    required this.on,
    this.onTap,
  });

  final String letter;
  final String name;
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Smaller where it only shows the days
    final double size = onTap == null ? 28 : 36;
    final chip = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: on ? palette.primary : Colors.transparent,
        border: on ? null : Border.all(color: palette.border),
      ),
      child: Text(
        letter,
        style: AppTextStyles.bodySmall.copyWith(
          color: on ? palette.primaryForeground : palette.foreground,
        ),
      ),
    );
    if (onTap == null) return chip;
    return Semantics(
      button: true,
      selected: on,
      label: name,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(4), child: chip),
      ),
    );
  }
}
