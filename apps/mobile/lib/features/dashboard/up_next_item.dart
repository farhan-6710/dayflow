import 'package:dayflow/constants/app_icons.dart';
import 'package:dayflow/features/dashboard/coming_today.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/app_icon.dart';
import 'package:dayflow/widgets/cards/app_card.dart';
import 'package:dayflow/widgets/soft_chip.dart';
import 'package:material_ui/material_ui.dart';

/// One card of `UpNextStack`: what it is, when, and how long until then. The ring
/// around the icon fills in the last hour.
class UpNextItem extends StatelessWidget {
  const UpNextItem({
    super.key,
    required this.item,
    required this.index,
    required this.count,
    required this.now,
  });

  final ComingItem item;
  final int index;
  final int count;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final left = item.minutes - (now.hour * 60 + now.minute);
    final small = AppTextStyles.caption.copyWith(
      color: palette.mutedForeground,
    );
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      child: Row(
        spacing: AppSpace.md,
        children: [
          _CountdownIcon(isReminder: item.isReminder, minutesLeft: left),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  index == 0 ? 'Up next today' : 'Later today',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: small.copyWith(color: palette.brandText),
                ),
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: palette.foreground,
                  ),
                ),
                Text(item.time, style: small),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: AppSpace.xs,
            children: [
              SoftChip('in ${TimeText.span(left)}'),
              if (count > 1) Text('${index + 1} of $count', style: small),
            ],
          ),
        ],
      ),
    );
  }
}

/// The bell or task icon, in a ring that fills in the last hour.
class _CountdownIcon extends StatelessWidget {
  const _CountdownIcon({required this.isReminder, required this.minutesLeft});

  static const _ringSize = 46.0;
  static const _discSize = 36.0;

  final bool isReminder;
  final int minutesLeft;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.square(
            dimension: _ringSize,
            child: CircularProgressIndicator(
              value: (1 - minutesLeft / 60).clamp(0, 1).toDouble(),
              strokeWidth: 2,
              color: palette.brand,
              backgroundColor: palette.border,
            ),
          ),
          CircleAvatar(
            radius: _discSize / 2,
            backgroundColor: palette.primary,
            child: AppIcon(
              isReminder ? AppIcons.reminders : AppIcons.tasks,
              size: 20,
              color: palette.primaryForeground,
            ),
          ),
        ],
      ),
    );
  }
}
