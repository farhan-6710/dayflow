import 'package:material_ui/material_ui.dart';

import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/app_theme.dart';
import 'package:dayflow/widgets/app_icon_button.dart';

/// The charcoal top of the menu, like the banner on Home: avatar, name and
/// email, which open the profile, and a button to close the menu.
class MenuHeader extends StatelessWidget {
  const MenuHeader({super.key, required this.onOpenProfile});

  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    // Dark in both themes, so its text uses the dark one
    return Theme(
      data: AppTheme.dark,
      child: Material(
        color: AppColors.banner,
        child: SafeArea(
          left: false,
          bottom: false,
          child: Stack(
            children: [
              _Person(onTap: onOpenProfile),
              Positioned(
                top: AppSpace.xs,
                right: AppSpace.xs,
                child: AppIconButton(
                  icon: Icons.close_rounded,
                  size: 22,
                  label: 'Close menu',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Person extends StatelessWidget {
  const _Person({required this.onTap});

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
                CircleAvatar(
                  radius: 26,
                  backgroundColor: palette.chartAccent,
                  child: Text(
                    profile?.initials ?? '',
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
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
                          color: palette.foreground.withValues(alpha: 0.75),
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        'View profile',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: palette.chartAccent,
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
