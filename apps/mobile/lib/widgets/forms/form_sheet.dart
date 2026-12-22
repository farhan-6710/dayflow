import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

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
            FormSheetTitle(title: title, child: form),
          ],
        ),
      ),
    ),
  );
}

/// Lets the form in a sheet name what it saves.
class FormSheetTitle extends InheritedWidget {
  const FormSheetTitle({super.key, required this.title, required super.child});

  final String title;

  /// "New task" saves as "Adding task", "Edit task" as "Saving task".
  static String savingTextOf(BuildContext context) {
    final sheet = context.dependOnInheritedWidgetOfExactType<FormSheetTitle>();
    final title = sheet?.title ?? '';
    if (title.startsWith('New ')) return 'Adding ${title.substring(4)}';
    if (title.startsWith('Edit ')) return 'Saving ${title.substring(5)}';
    return 'Saving';
  }

  @override
  bool updateShouldNotify(FormSheetTitle old) => title != old.title;
}
