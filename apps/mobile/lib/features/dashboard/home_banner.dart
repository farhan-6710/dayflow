import 'dart:async';

import 'package:dayflow/features/dashboard/day_dial.dart';
import 'package:dayflow/features/dashboard/up_next.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/utils/time_text.dart';
import 'package:dayflow/widgets/brand_text.dart';
import 'package:dayflow/widgets/page/page_banner.dart';
import 'package:material_ui/material_ui.dart';

/// The banner on top of Home: the time, the date, where the day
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
    final now = DateTime.now();
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return PageBanner(
      // Landscape is low, so everything shares one row there
      child: isLandscape
          ? Row(
              spacing: AppSpace.xxl,
              children: [
                _Clock(now: now),
                Expanded(child: UpNext(now: now)),
                DayDial(now: now),
              ],
            )
          : Column(
              spacing: AppSpace.lg,
              children: [
                Row(
                  children: [
                    Expanded(child: _Clock(now: now)),
                    DayDial(now: now),
                  ],
                ),
                UpNext(now: now),
              ],
            ),
    );
  }
}

/// The time, and the date under it.
class _Clock extends StatelessWidget {
  const _Clock({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BrandText(
          TimeText.format(TimeOfDay.fromDateTime(now)),
          style: AppTextStyles.clock,
        ),
        Text(
          DateFormatters.longDay(now),
          style: AppTextStyles.label.copyWith(
            color: palette.foreground.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}
