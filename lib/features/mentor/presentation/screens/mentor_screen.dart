import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/features/mentor/presentation/controllers/mentor_controller.dart';
import 'package:skillbridge_ai/features/mentor/presentation/widgets/chat_bubble_widget.dart';
import 'package:skillbridge_ai/features/mentor/presentation/widgets/mentor_input_bar.dart';

class MentorScreen extends ConsumerStatefulWidget {
  const MentorScreen({super.key});

  @override
  ConsumerState<MentorScreen> createState() => _MentorScreenState();
}

class _MentorScreenState extends ConsumerState<MentorScreen> {
  final ScrollController _scrollController = ScrollController();

  final List<String> _quickPrompts = [
    'How should we check bdapps carrier billing status on startup offline?',
    'Review my Riverpod AsyncNotifier provider for SOLID separation.',
    'Debug Dio network exception and timeout settings.',
    'Explain PostgreSQL pgvector ivfflat cosine indexing.',
  ];

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chatAsync = ref.watch(mentorControllerProvider);
    final isTyping = ref.watch(isAiTypingProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.smart_toy, color: SkillBridgeColors.bdappsEmerald),
            const SizedBox(width: 10),
            Text('24/7 AI Engineering Mentor', style: SkillBridgeTypography.textTheme.headlineMedium?.copyWith(fontSize: 19)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: SkillBridgeColors.textSecondary),
            tooltip: 'Clear Chat History',
            onPressed: () => ref.read(mentorControllerProvider.notifier).clearAllChat(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: SkillBridgeColors.surfaceCard,
            child: Row(
              children: [
                const Icon(Icons.shield_outlined, color: SkillBridgeColors.bdappsEmerald, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Powered by Gemini 2.5 Pro + pgvector RAG context (bdapps Carrier Billing & Clean Architecture rules loaded).',
                    style: SkillBridgeTypography.textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: chatAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: SkillBridgeColors.bdappsEmerald)),
              error: (err, stack) => Center(child: Text('Chat error: $err', style: const TextStyle(color: SkillBridgeColors.errorRose))),
              data: (messages) {
                _scrollToBottom();
                if (messages.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.code_off, size: 48, color: SkillBridgeColors.textSecondary),
                          const SizedBox(height: 16),
                          Text('No active RAG queries.', style: SkillBridgeTypography.textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Text('Select a quick prompt below or type your architectural question:', style: SkillBridgeTypography.textTheme.bodySmall),
                          const SizedBox(height: 20),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: _quickPrompts.map((prompt) {
                              return ActionChip(
                                label: Text(prompt, style: const TextStyle(fontSize: 12, color: SkillBridgeColors.accentIndigo)),
                                backgroundColor: SkillBridgeColors.surfaceCard,
                                side: const BorderSide(color: SkillBridgeColors.accentIndigo),
                                onPressed: () {
                                  ref.read(mentorControllerProvider.notifier).sendUserMessage(message: prompt);
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(top: 16, bottom: 20),
                  itemCount: messages.length + (isTyping ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == messages.length) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 16, bottom: 16),
                        child: Row(
                          children: [
                            const CircularProgressIndicator(strokeWidth: 2, color: SkillBridgeColors.bdappsEmerald),
                            const SizedBox(width: 12),
                            Text(
                              'Gemini 2.5 Pro is synthesizing RAG architecture response...',
                              style: SkillBridgeTypography.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                            ),
                          ],
                        ),
                      );
                    }
                    return ChatBubbleWidget(message: messages[index]);
                  },
                );
              },
            ),
          ),
          const MentorInputBar(),
        ],
      ),
    );
  }
}
