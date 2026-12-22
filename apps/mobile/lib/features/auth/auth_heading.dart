import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/title_and_note.dart';
import 'package:material_ui/material_ui.dart';

/// The title above a form of the sign-in screen, and a line under it.
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: TitleAndNote(
        title: title,
        titleStyle: AppTextStyles.bannerTitle,
        titleLines: null,
        note: text,
        noteStyle: AppTextStyles.body,
        noteLines: null,
        spacing: AppSpace.xs,
      ),
    );
  }
}
