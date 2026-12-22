import 'package:dayflow/features/projects/note_markdown_style.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/utils/safe_link.dart';
import 'package:dayflow/widgets/cards/app_card.dart';
import 'package:dayflow/widgets/tabs/tab_fade_in.dart';
import 'package:dayflow/widgets/tabs/underline_tabs.dart';
import 'package:dayflow/widgets/toast/app_toast.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

/// Preview (the rendered note) and Markdown (the source) over the same text,
/// as on web. Editing happens in Markdown; Preview is read-only on mobile.
class NoteBodyEditor extends StatefulWidget {
  const NoteBodyEditor({
    super.key,
    required this.controller,
    required this.startInPreview,
  });

  final TextEditingController controller;

  /// Existing notes open in Preview; a new, empty note opens in Markdown.
  final bool startInPreview;

  @override
  State<NoteBodyEditor> createState() => _NoteBodyEditorState();
}

class _NoteBodyEditorState extends State<NoteBodyEditor> {
  static const _tabs = ['Preview', 'Markdown'];
  late int _tab = widget.startInPreview ? 0 : 1;

  Future<void> _openLink(String? href) async {
    final opened = href != null && await SafeLink.open(href);
    if (!opened && mounted) showAppToast(context, "Couldn't open this link");
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final body = AppTextStyles.body.copyWith(color: palette.foreground);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpace.md,
      children: [
        UnderlineTabs(
          labels: _tabs,
          selected: _tab,
          onSelect: (tab) => setState(() => _tab = tab),
        ),
        TabFadeIn(
          tab: _tab,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_tab == 1)
                TextField(
                  controller: widget.controller,
                  minLines: 12,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  style: body,
                  decoration: const InputDecoration(
                    hintText: 'Write in Markdown: ## heading, **bold**, - list',
                    contentPadding: EdgeInsets.all(AppSpace.md),
                  ),
                )
              else
                AppCard(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  child: widget.controller.text.trim().isEmpty
                      ? Text(
                          'Nothing to preview yet. Write in the Markdown tab.',
                          style: body.copyWith(color: palette.mutedForeground),
                        )
                      : MarkdownBody(
                          data: widget.controller.text,
                          onTapLink: (_, href, _) => _openLink(href),
                          styleSheet: noteMarkdownStyle(palette),
                        ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
