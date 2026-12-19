import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// The initials of who is signed in, in a coral circle.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.initials, required this.size});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: palette.accent,
      child: Text(
        initials,
        style: AppTextStyles.pageTitle.copyWith(color: palette.onAccent),
      ),
    );
  }
}
