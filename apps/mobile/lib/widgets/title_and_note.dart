import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// A title with a quieter line under it, as in most rows and cards. An empty
/// or missing [note] shows no line.
class TitleAndNote extends StatelessWidget {
  const TitleAndNote({
    super.key,
    required this.title,
    this.note,
    this.titleStyle = AppTextStyles.body,
    this.noteStyle = AppTextStyles.bodySmall,
    this.titleLines = 1,
    this.noteLines = 1,
    this.spacing = 0,
  });

  final String title;
  final String? note;

  /// A colour in one of the styles replaces the usual one.
  final TextStyle titleStyle;
  final TextStyle noteStyle;

  /// The most lines before "…". Null shows everything.
  final int? titleLines;
  final int? noteLines;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final note = this.note ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: spacing,
      children: [
        _text(title, titleStyle, palette.foreground, titleLines),
        if (note.isNotEmpty)
          _text(note, noteStyle, palette.mutedForeground, noteLines),
      ],
    );
  }

  Widget _text(String text, TextStyle style, Color color, int? lines) => Text(
    text,
    maxLines: lines,
    overflow: lines == null ? null : TextOverflow.ellipsis,
    style: TextStyle(color: color).merge(style),
  );
}
