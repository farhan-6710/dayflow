import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/popup_themes.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/theme/surfaces.dart';

/// The light and dark Material themes, built from the same palette tokens.
/// Shared component looks (button shape, input borders) live here, so widgets
/// only set what differs.
abstract final class AppTheme {
  static final light = _build(AppColors.light, Brightness.light);
  static final dark = _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
    );
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: BorderSide(color: p.border),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Ovo',
      scaffoldBackgroundColor: p.background,
      extensions: [p],
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: p.primary,
        onPrimary: p.primaryForeground,
        secondary: p.secondary,
        onSecondary: p.foreground,
        error: p.destructive,
        onError: p.card,
        surface: p.card,
        onSurface: p.foreground,
        outline: p.border,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: controlShape,
          textStyle: AppTextStyles.body,
          elevation: 0,
          backgroundBuilder: raisedButton,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: controlShape,
          textStyle: AppTextStyles.body,
          foregroundColor: p.foreground,
          backgroundColor: p.raised,
          side: BorderSide(color: p.border),
          elevation: 0,
          backgroundBuilder: quietButton,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: p.field,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: p.brand),
        ),
      ),
      // Orange: what you can tap in a line of text, what is on, what is busy
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.brandText,
          textStyle: AppTextStyles.label,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: whenOn(Colors.white),
        trackColor: whenOn(p.brand),
      ),
      // A box to tick is orange, and green once it is done
      checkboxTheme: CheckboxThemeData(
        side: BorderSide(color: p.brandText, width: 1.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        fillColor: whenOn(p.success),
        checkColor: const WidgetStatePropertyAll(Colors.white),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.brand),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.brand,
        selectionColor: p.brand.withValues(alpha: 0.3),
        selectionHandleColor: p.brand,
      ),
      dialogTheme: dialogThemeOf(p),
      datePickerTheme: datePickerThemeOf(p),
      bottomSheetTheme: BottomSheetThemeData(
        dragHandleColor: p.mutedForeground.withValues(alpha: 0.5),
      ),
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      textTheme: TextTheme(
        bodyMedium: AppTextStyles.body.copyWith(color: p.foreground),
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
