import 'package:dayflow/app/app_tab.dart';
import 'package:dayflow/data/app_data.dart';
import 'package:dayflow/features/assistant/assistant_background.dart';
import 'package:dayflow/features/assistant/assistant_composer.dart';
import 'package:dayflow/features/assistant/assistant_header.dart';
import 'package:dayflow/features/assistant/assistant_links.dart';
import 'package:dayflow/features/assistant/assistant_messages.dart';
import 'package:dayflow/features/assistant/assistant_welcome.dart';
import 'package:dayflow/services/api_client.dart';
import 'package:dayflow/theme/app_palette.dart';
import 'package:dayflow/utils/date_formatters.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The chat with Flowy: the header, the conversation (or a welcome with
/// questions to start with), and the box to type in, above the keyboard.
class AssistantScreen extends StatelessWidget {
  const AssistantScreen({super.key, required this.page, required this.openTab});

  /// The page it was opened from, so "where am I?" has an answer.
  final AppTab page;
  final ValueChanged<AppTab> openTab;

  /// The web address of the same page, which the server knows.
  static const _paths = {
    AppTab.home: '/workspace/dashboard',
    AppTab.calendar: '/workspace/my-calendar',
    AppTab.projects: '/workspace/projects-management',
    AppTab.reminders: '/workspace/reminders',
    AppTab.profile: '/workspace/account',
  };

  @override
  Widget build(BuildContext context) {
    final data = AppDataScope.of(context);
    final chat = data.assistant;
    final name = data.profile.data?.name ?? '';
    // What Flowy should know with each question
    Json whereAmI() {
      final now = DateTime.now();
      return {
        'userName': name,
        'today':
            '${DateFormatters.weekdays[now.weekday % 7]} '
            '${DateFormatters.monthDay(now)} ${now.year}',
        'currentPath': _paths[page],
      };
    }

    void ask(String question) {
      HapticFeedback.selectionClick();
      chat.ask(question, whereAmI());
    }

    // The drawing sits behind the whole screen, at its bottom: the keyboard
    // covers it instead of pushing it up with the chat
    return ColoredBox(
      color: context.palette.background,
      child: Stack(
        children: [
          const Positioned.fill(child: AssistantBackground()),
          Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                AssistantHeader(chat: chat),
                Expanded(
                  child: ListenableBuilder(
                    listenable: chat,
                    builder: (context, _) => chat.messages.isEmpty
                        ? AssistantWelcome(name: name, onAsk: ask)
                        : AssistantMessages(
                            chat: chat,
                            onRetry: () => chat.retry(whereAmI()),
                            onLink: (link) =>
                                openAssistantLink(context, link, openTab),
                          ),
                  ),
                ),
                AssistantComposer(chat: chat, onSend: ask),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
