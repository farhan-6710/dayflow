import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/menus/app_dropdown.dart';
import 'package:dayflow/widgets/menus/dropdown_row.dart';
import 'package:material_ui/material_ui.dart';

/// A label above a dropdown, matching `AppTextField`. Each option is a
/// value and its label. A null [onChanged] locks the choice.
class AppDropdownField<T> extends StatefulWidget {
  const AppDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(T, String)> options;
  final ValueChanged<T>? onChanged;

  @override
  State<AppDropdownField<T>> createState() => _AppDropdownFieldState<T>();
}

class _AppDropdownFieldState<T> extends State<AppDropdownField<T>> {
  bool _isOpen = false;

  /// [field] is the box itself, without the label above it.
  Future<void> _open(BuildContext field) async {
    setState(() => _isOpen = true);
    // The position, because a value can be null ("Myself")
    final picked = await showAppDropdown<int>(
      field,
      matchWidth: true,
      rows: [
        for (final (index, (option, text)) in widget.options.indexed)
          DropdownRow(
            label: text,
            value: index,
            isSelected: option == widget.value,
          ),
      ],
    );
    if (!mounted) return;
    setState(() => _isOpen = false);
    if (picked == null) return;
    final (value, _) = widget.options[picked];
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isLocked = widget.onChanged == null;
    // `$1` is the first part of an option: its value
    final (_, text) = widget.options.firstWhere(
      (option) => option.$1 == widget.value,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.label.copyWith(color: palette.foreground),
        ),
        Builder(
          builder: (field) => Semantics(
            button: true,
            enabled: !isLocked,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.control),
              onTap: isLocked ? null : () => _open(field),
              child: InputDecorator(
                isFocused: _isOpen,
                decoration: InputDecoration(
                  enabled: !isLocked,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: 12,
                  ),
                  suffixIcon: AnimatedRotation(
                    turns: _isOpen ? 0.5 : 0,
                    duration: const Duration(milliseconds: 160),
                    child: const Icon(Icons.expand_more_rounded),
                  ),
                ),
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    color: isLocked
                        ? palette.mutedForeground
                        : palette.foreground,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
