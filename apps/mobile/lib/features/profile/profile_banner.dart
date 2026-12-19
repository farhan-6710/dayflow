import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/page_banner.dart';

/// The banner of Profile: avatar, name, email and since when.
class ProfileBanner extends StatelessWidget {
  const ProfileBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final query = AppDataScope.of(context).profile;
    return PageBanner(
      child: ListenableBuilder(
        listenable: query,
        builder: (context, _) {
          final profile = query.data;
          final since = profile == null
              ? ''
              : 'Member since ${DateFormatters.monthYear(profile.memberSince)}';
          return Row(
            spacing: AppSpace.lg,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: context.palette.chartAccent,
                child: Text(
                  profile?.initials ?? '',
                  style: AppTextStyles.greeting.copyWith(color: Colors.white),
                ),
              ),
              Expanded(
                child: BannerTitle(
                  title: profile?.name ?? '',
                  summary: '${profile?.email ?? ''}\n$since',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
