import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_colors.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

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
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: controlShape,
          textStyle: AppTextStyles.body,
          foregroundColor: p.foreground,
          side: BorderSide(color: p.border),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: p.card,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: p.accent),
        ),
      ),
      // Coral: what you can tap in a line of text, what is on, what is busy
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accentText,
          textStyle: AppTextStyles.label,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: _whenOn(Colors.white),
        trackColor: _whenOn(p.accent),
      ),
      // A box to tick is coral, and green once it is done
      checkboxTheme: CheckboxThemeData(
        side: BorderSide(color: p.accentText, width: 1.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        fillColor: _whenOn(p.success),
        checkColor: const WidgetStatePropertyAll(Colors.white),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: p.accent),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.accent,
        selectionColor: p.accent.withValues(alpha: 0.3),
        selectionHandleColor: p.accent,
      ),
      // A border, because a shadow does not show in the dark
      popupMenuTheme: PopupMenuThemeData(
        color: p.card,
        surfaceTintColor: Colors.transparent,
        shape: controlShape.copyWith(side: BorderSide(color: p.border)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: p.border),
        ),
      ),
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

  /// [color] for a switch or box that is on. Off keeps Material's quiet look.
  static WidgetStateProperty<Color?> _whenOn(Color color) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? color : null,
      );
}
