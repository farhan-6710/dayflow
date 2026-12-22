import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/profile_avatar.dart';

/// Who is signed in: avatar, name and email. Tapping opens the profile.
class MenuPerson extends StatelessWidget {
  const MenuPerson({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final query = AppDataScope.of(context).profile;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: ListenableBuilder(
          listenable: query,
          builder: (context, _) {
            final profile = query.data;
            return Row(
              spacing: AppSpace.md,
              children: [
                ProfileAvatar(initials: profile?.initials ?? '', size: 60),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        // Keeps a long name clear of the close button
                        padding: const EdgeInsets.only(right: AppSpace.xxl),
                        child: Text(
                          profile?.name ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.pageTitle.copyWith(
                            color: palette.foreground,
                          ),
                        ),
                      ),
                      Text(
                        profile?.email ?? '',
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: palette.foreground.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        'View profile',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: palette.foreground,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
