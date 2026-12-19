import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// Opens [form], built with a `SheetForm`, in a bottom sheet.
Future<void> showFormSheet(
  BuildContext context, {
  required String title,
  required Widget form,
}) {
  final palette = context.palette;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: palette.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    // The bottom inset keeps the fields above the keyboard
    builder: (context) => SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpace.lg,
        0,
        AppSpace.lg,
        AppSpace.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.lg,
          children: [
            Text(
              title,
              style: AppTextStyles.sectionTitle.copyWith(
                color: palette.foreground,
              ),
            ),
            form,
          ],
        ),
      ),
    ),
  );
}
