import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// A short message at the bottom of the screen.
void showAppToast(BuildContext context, String message) =>
    showToastIn(ScaffoldMessenger.of(context), context.palette, message);

/// [showAppToast] for after an `await`, when the widget may be gone, such as a
/// deleted row.
void showToastIn(
  ScaffoldMessengerState messenger,
  AppPalette palette,
  String message,
) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(color: palette.border),
        ),
        duration: const Duration(seconds: 2),
        content: Text(
          message,
          style: AppTextStyles.bodySmall.copyWith(color: palette.foreground),
        ),
      ),
    );
}
