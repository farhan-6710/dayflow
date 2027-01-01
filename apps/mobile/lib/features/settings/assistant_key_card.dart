import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/data/query.dart';
import 'package:dayflow/features/settings/assistant_key_form.dart';
import 'package:dayflow/models/assistant_key.dart';
import 'package:dayflow/services/assistant_key_service.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/app_confirm_dialog.dart';
import 'package:dayflow/widgets/cards/section_card.dart';
import 'package:dayflow/widgets/load_view.dart';
import 'package:dayflow/widgets/toast/save_with_toast.dart';
import 'package:material_ui/material_ui.dart';

/// The user's own Gemini API key for Flowy: a field to add one, or how the
/// saved one ends, with Replace and Remove.
class AssistantKeyCard extends StatefulWidget {
  const AssistantKeyCard({super.key});

  @override
  State<AssistantKeyCard> createState() => _AssistantKeyCardState();
}

class _AssistantKeyCardState extends State<AssistantKeyCard> {
  final _assistantKey = Query(getAssistantKey);
  bool _isReplacing = false;
  bool _isRemoving = false;

  @override
  void initState() {
    super.initState();
    _assistantKey.load();
  }

  @override
  void dispose() {
    _assistantKey.dispose();
    super.dispose();
  }

  Future<void> _showSaved() async {
    await _assistantKey.load();
    if (mounted) setState(() => _isReplacing = false);
  }

  Future<void> _remove() async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Remove your API key?',
      message:
          "${BrandManifest.assistantName} can't answer until you add a key "
          'again.',
      confirmLabel: 'Remove',
    );
    if (!confirmed || !mounted) return;
    setState(() => _isRemoving = true);
    await saveWithToast(
      context,
      deleteAssistantKey,
      done: 'API key removed',
      savingText: 'Removing your API key',
    );
    await _assistantKey.load();
    if (mounted) setState(() => _isRemoving = false);
  }

  @override
  Widget build(BuildContext context) => SectionCard(
    title: '${BrandManifest.assistantName}, your assistant',
    summary:
        '${BrandManifest.assistantName} answers with your own Gemini API key',
    bodyPadding: SectionCard.formPadding,
    children: [
      LoadView(
        queries: [_assistantKey],
        builder: (_) => _isReplacing || !_assistantKey.data!.isSaved
            ? AssistantKeyForm(
                onSaved: _showSaved,
                onCancel: _isReplacing
                    ? () => setState(() => _isReplacing = false)
                    : null,
              )
            : _savedKey(_assistantKey.data!),
      ),
    ],
  );

  Widget _savedKey(AssistantKey saved) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpace.md,
      children: [
        Text(
          saved.lastFour == null
              ? "The saved key can't be read. Add it again."
              : 'Your key is saved. It ends in ${saved.lastFour}.',
          style: AppTextStyles.body.copyWith(color: palette.foreground),
        ),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            OutlinedButton(
              onPressed: _isRemoving
                  ? null
                  : () => setState(() => _isReplacing = true),
              child: const Text('Replace'),
            ),
            OutlinedButton(
              onPressed: _isRemoving ? null : _remove,
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.destructive,
              ),
              child: const Text('Remove'),
            ),
          ],
        ),
      ],
    );
  }
}
