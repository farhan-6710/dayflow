import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:dayflow/features/dashboard/day_arc.dart';
import 'package:dayflow/features/dashboard/up_next.dart';
import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// The charcoal banner on top of Home: the time, the date, where the day
/// stands, and what comes next.
class HomeBanner extends StatefulWidget {
  const HomeBanner({super.key});

  @override
  State<HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends State<HomeBanner> {
  late final Timer _clock;

  @override
  void initState() {
    super.initState();
    // Often enough that the minute is never far behind
    _clock = Timer.periodic(const Duration(seconds: 5), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final now = DateTime.now();
    final side = PageScaffold.sideOf(context);
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final time = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          TimeText.format(TimeOfDay.fromDateTime(now)),
          style: AppTextStyles.clock.copyWith(color: palette.foreground),
        ),
        Text(
          DateFormatters.longDay(now),
          style: AppTextStyles.label.copyWith(
            color: palette.foreground.withValues(alpha: 0.75),
          ),
        ),
      ],
    );
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.banner,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(side, AppSpace.sm, side, AppSpace.lg),
      child: SafeArea(
        top: false,
        bottom: false,
        // Landscape is low, so everything shares one row there
        child: isLandscape
            ? Row(
                spacing: AppSpace.xxl,
                children: [
                  time,
                  Expanded(child: UpNext(now: now)),
                  DayArc(now: now),
                ],
              )
            : Column(
                spacing: AppSpace.lg,
                children: [
                  Row(
                    children: [
                      Expanded(child: time),
                      DayArc(now: now),
                    ],
                  ),
                  UpNext(now: now),
                ],
              ),
      ),
    );
  }
}
