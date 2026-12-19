import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/dashboard/home_banner.dart';
import 'package:dayflow/features/dashboard/home_cards.dart';
import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_theme.dart';
import 'package:dayflow/widgets/page_scaffold.dart';

/// Home: a banner with the day at a glance, then a card for each thing to act
/// on. The brand bar stays on top while the rest scrolls.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onOpenTab});

  final ValueChanged<AppTab> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final side = PageScaffold.sideOf(context);
    return Column(
      children: [
        // The banner is dark in both themes, so its text uses the dark one
        AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
          ),
          child: ColoredBox(
            color: AppColors.banner,
            child: Theme(
              data: AppTheme.dark,
              child: const SafeArea(bottom: false, child: PageTopBar()),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: AppDataScope.of(context).loadAll,
            child: ListView(
              // Pull to refresh needs a list that scrolls even when it is short
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                Theme(data: AppTheme.dark, child: const HomeBanner()),
                SafeArea(
                  top: false,
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      side,
                      AppSpace.lg,
                      side,
                      AppSpace.xxl,
                    ),
                    child: HomeCards(onOpenTab: onOpenTab),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
