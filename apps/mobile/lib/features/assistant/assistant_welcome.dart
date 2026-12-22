import 'package:dayflow/constants/brand_manifest.dart';
import 'package:dayflow/features/assistant/assistant_logo.dart';
import 'package:dayflow/features/assistant/assistant_suggestion.dart';
import 'package:dayflow/features/assistant/staggered_in.dart';
import 'package:dayflow/theme/app_dimensions.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/theme/app_text_styles.dart';
import 'package:dayflow/widgets/brand_text.dart';
import 'package:material_ui/material_ui.dart';

/// Before the first question: who Flowy is, and four questions it answers
/// well, as on web. They come in one after the other (`StaggeredIn`).
class AssistantWelcome extends StatefulWidget {
  const AssistantWelcome({super.key, required this.name, required this.onAsk});

  final String name;
  final ValueChanged<String> onAsk;

  @override
  State<AssistantWelcome> createState() => _AssistantWelcomeState();
}

class _AssistantWelcomeState extends State<AssistantWelcome>
    with SingleTickerProviderStateMixin {
  late final _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
    } else {
      _enter.forward();
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  Widget _part(int index, Widget child) =>
      StaggeredIn(animation: _enter, index: index, child: child);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final name = widget.name.split(' ').first;
    final title = AppTextStyles.bannerTitle.copyWith(color: palette.foreground);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.xxl * 1.5,
        AppSpace.xl,
        AppSpace.xl,
      ),
      children: [
        _part(
          0,
          Center(
            child: Container(
              width: 76,
              height: 76,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: palette.border),
              ),
              child: AssistantLogo(size: 42, color: palette.brandText),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xl),
        _part(
          1,
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              Text('Hello, ', style: title),
              BrandText('${name.isEmpty ? 'there' : name}!', style: title),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        _part(
          2,
          Text(
            "I'm ${BrandManifest.assistantName}, your ${BrandManifest.name} "
            'assistant. Ask me about your tasks, projects, clients and notes, '
            'or how to get started.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(
              color: palette.mutedForeground,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xxl),
        for (final (index, (label, icon)) in AssistantSuggestion.all.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: _part(
              3 + index,
              AssistantSuggestion(label, icon, widget.onAsk),
            ),
          ),
      ],
    );
  }
}
