import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/constants/app_routes.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/widgets/app_card.dart';

/// The signed-in user's avatar, name and email at the top of More.
/// Tapping it opens Account.
class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final profile = AppDataScope.of(context).account.profile;
    return ValueListenableBuilder(
      valueListenable: profile,
      builder: (context, profile, _) => AppCard(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.account),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 31,
                    backgroundColor: palette.primary,
                    child: Text(
                      profile.initials,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 20,
                        color: palette.primaryForeground,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          profile.name,
                          style: AppTextStyles.body.copyWith(
                            fontSize: 17,
                            color: palette.foreground,
                          ),
                        ),
                        Text(
                          profile.email,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: palette.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: palette.foreground),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
