import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/status_filter.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// All, Active and Inactive pills with counts. The row runs past the page
/// gutter to the screen edges and scrolls sideways, as in the reference.
class StatusFilterRow extends StatelessWidget {
  const StatusFilterRow({
    super.key,
    required this.allLabel,
    required this.total,
    required this.active,
    required this.selected,
    required this.onSelect,
  });

  final String allLabel;
  final int total;
  final int active;
  final StatusFilter selected;
  final ValueChanged<StatusFilter> onSelect;

  @override
  Widget build(BuildContext context) {
    final pills = [
      (StatusFilter.all, allLabel, total),
      (StatusFilter.active, 'Active', active),
      (StatusFilter.inactive, 'Inactive', total - active),
    ];
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: 44,
        child: OverflowBox(
          maxWidth: constraints.maxWidth + AppSpace.page * 2,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.page),
            itemCount: pills.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpace.sm),
            itemBuilder: (_, index) {
              final (filter, label, count) = pills[index];
              return _FilterPill(
                label: label,
                count: count,
                selected: filter == selected,
                onTap: () => onSelect(filter),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = selected
        ? palette.primaryForeground
        : palette.mutedForeground;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? palette.primary : palette.secondary,
            borderRadius: BorderRadius.circular(AppRadius.control + 4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(color: foreground),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: foreground.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  '$count',
                  style: AppTextStyles.caption.copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
