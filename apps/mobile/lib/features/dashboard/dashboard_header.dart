import 'package:material_ui/material_ui.dart';

import 'package:dayflow/constants/app_assets.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/app_palette.dart';

/// Greeting for the time of day, user name and today's date, beside the plant.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.name, required this.now});

  /// The profile's display name.
  final String name;
  final DateTime now;

  static const _afternoonFrom = 12;
  static const _eveningFrom = 17;

  String get _greeting => switch (now.hour) {
    < _afternoonFrom => 'Good Morning,',
    < _eveningFrom => 'Good Afternoon,',
    _ => 'Good Evening,',
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: AppSpace.sm, top: AppSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _greeting,
                  style: AppTextStyles.greeting.copyWith(
                    color: palette.foreground,
                  ),
                ),
                Text(
                  name,
                  style: AppTextStyles.greeting.copyWith(
                    color: palette.chartAccent,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  DateFormatters.weekdayMonthDay(now),
                  style: AppTextStyles.body.copyWith(
                    color: palette.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
        ),
        Image.asset(
          AppAssets.heroPlant,
          width: 100,
          excludeFromSemantics: true,
        ),
      ],
    );
  }
}
