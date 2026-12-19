import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';

/// Every Markdown style the note preview uses, from DayFlow tokens. Set in
/// full because the Markdown package can't read the `material_ui` theme.
MarkdownStyleSheet noteMarkdownStyle(AppPalette palette) {
  final body = AppTextStyles.body.copyWith(color: palette.foreground);
  final heading = AppTextStyles.sectionTitle.copyWith(
    color: palette.foreground,
  );
  final quiet = BoxDecoration(
    color: palette.secondary,
    borderRadius: BorderRadius.circular(AppRadius.control),
  );
  return MarkdownStyleSheet(
    p: body,
    h1: heading.copyWith(fontSize: 19),
    h2: heading,
    h3: heading.copyWith(fontSize: 14.5),
    em: body.copyWith(fontStyle: FontStyle.italic),
    // Ovo has one weight, so bold is shown with the heading face instead.
    strong: body.copyWith(fontFamily: heading.fontFamily),
    a: body.copyWith(
      color: palette.chartAccent,
      decoration: TextDecoration.underline,
    ),
    listBullet: body,
    blockquote: body.copyWith(color: palette.mutedForeground),
    blockquoteDecoration: quiet,
    blockquotePadding: const EdgeInsets.all(AppSpace.md),
    code: AppTextStyles.bodySmall.copyWith(
      color: palette.foreground,
      backgroundColor: palette.secondary,
    ),
    codeblockDecoration: quiet,
    codeblockPadding: const EdgeInsets.all(AppSpace.md),
    horizontalRuleDecoration: BoxDecoration(
      border: Border(top: BorderSide(color: palette.border)),
    ),
    blockSpacing: AppSpace.md,
  );
}
