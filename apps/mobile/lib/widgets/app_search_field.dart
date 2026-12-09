import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// A compact search input with a leading magnifier. Borders come from the theme.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.hint,
    this.onChanged,
    this.focusNode,
  });

  final String hint;
  final ValueChanged<String>? onChanged;

  /// Lets a screen move the cursor here, for example from a search icon.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      height: 44,
      child: TextField(
        onChanged: onChanged,
        focusNode: focusNode,
        style: AppTextStyles.bodySmall.copyWith(color: palette.foreground),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTextStyles.bodySmall.copyWith(
            color: palette.mutedForeground,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 20,
            color: palette.foreground,
          ),
          contentPadding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
