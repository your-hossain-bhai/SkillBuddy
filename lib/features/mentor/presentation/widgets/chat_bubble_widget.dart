import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/features/mentor/domain/entities/chat_message_entity.dart';

class ChatBubbleWidget extends StatelessWidget {
  const ChatBubbleWidget({required this.message, super.key});

  final ChatMessageEntity message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == MessageSender.user;
    final bubbleColor = isUser ? SkillBridgeColors.accentIndigo.withOpacity(0.25) : SkillBridgeColors.surfaceCard;
    final borderColor = isUser ? SkillBridgeColors.accentIndigo : SkillBridgeColors.borderGlass;

    return Padding(
      padding: EdgeInsets.only(
        left: isUser ? 48 : 16,
        right: isUser ? 16 : 48,
        bottom: 16,
      ),
      child: Column(
        crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isUser) ...[
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: SkillBridgeColors.bdappsEmerald.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.smart_toy, color: SkillBridgeColors.bdappsEmerald, size: 14),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Gemini 2.5 Pro (pgvector RAG)',
                  style: TextStyle(color: SkillBridgeColors.bdappsEmerald, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ] else ...[
                const Text(
                  'You',
                  style: TextStyle(color: SkillBridgeColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 11),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.person, color: SkillBridgeColors.textSecondary, size: 14),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 16),
              ),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  message.text,
                  style: SkillBridgeTypography.textTheme.bodyLarge?.copyWith(
                    color: isUser ? Colors.white : SkillBridgeColors.textPrimary,
                    height: 1.4,
                  ),
                ),
                if (message.codeSnippet != null && message.codeSnippet!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: SkillBridgeColors.obsidianBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: SkillBridgeColors.borderGlass),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.code, size: 14, color: Color(0xFF67E8F9)),
                                SizedBox(width: 6),
                                Text('Monospace Verification / Diff', style: TextStyle(color: Color(0xFF67E8F9), fontSize: 11, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            InkWell(
                              onTap: () {
                                Clipboard.setData(ClipboardData(text: message.codeSnippet!));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Code copied to clipboard!')),
                                );
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.all(4),
                                child: Icon(Icons.copy, size: 14, color: SkillBridgeColors.textSecondary),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Text(
                            message.codeSnippet!,
                            style: const TextStyle(
                              fontFamily: 'JetBrains Mono',
                              color: Color(0xFF67E8F9),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.1, end: 0);
  }
}
