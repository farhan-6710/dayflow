import 'package:material_ui/material_ui.dart';

import 'package:dayflow/models/profile.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:dayflow/widgets/app_card.dart';

/// Avatar, name, email, role and member-since date.
class ProfileSummaryCard extends StatelessWidget {
  const ProfileSummaryCard({
    super.key,
    required this.profile,
    required this.roleLabel,
  });

  final Profile profile;
  final String roleLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final muted = AppTextStyles.label.copyWith(color: palette.mutedForeground);
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        spacing: AppSpace.xs,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: palette.primary,
            child: Text(
              profile.initials,
              style: AppTextStyles.sectionTitle.copyWith(
                color: palette.primaryForeground,
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Text(
            profile.name,
            textAlign: TextAlign.center,
            style: AppTextStyles.sectionTitle.copyWith(
              color: palette.foreground,
            ),
          ),
          Text(profile.email, textAlign: TextAlign.center, style: muted),
          Text(roleLabel, style: muted),
          Text(
            'Member since ${DateFormatters.monthYear(profile.memberSince)}',
            style: muted,
          ),
        ],
      ),
    );
  }
}
