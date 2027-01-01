import 'package:dayflow/data/app_data_scope.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/page/page_banner.dart';
import 'package:dayflow/widgets/profile_avatar.dart';
import 'package:material_ui/material_ui.dart';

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
              ProfileAvatar(initials: profile?.initials ?? '', size: 64),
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
