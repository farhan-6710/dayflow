import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/profile.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';

/// Avatar, name, email and member-since date.
class ProfileSummary extends StatelessWidget {
  const ProfileSummary({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final since = DateFormatters.monthYear(profile.memberSince);
    return Row(
      spacing: AppSpace.md,
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: palette.primary,
          child: Text(
            profile.initials,
            style: AppTextStyles.sectionTitle.copyWith(
              color: palette.primaryForeground,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                profile.name,
                style: AppTextStyles.pageTitle.copyWith(
                  color: palette.foreground,
                ),
              ),
              Text(
                '${profile.email}\nMember since $since',
                style: AppTextStyles.bodySmall.copyWith(
                  color: palette.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
