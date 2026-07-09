import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/features/mentor/domain/entities/chat_message_entity.dart';
import 'package:skillbridge_ai/features/mentor/presentation/controllers/mentor_controller.dart';

class MentorInputBar extends ConsumerStatefulWidget {
  const MentorInputBar({super.key});

  @override
  ConsumerState<MentorInputBar> createState() => _MentorInputBarState();
}

class _MentorInputBarState extends ConsumerState<MentorInputBar> {
  final _msgController = TextEditingController();
  final _codeController = TextEditingController();
  bool _showCodeInput = false;

  @override
  void dispose() {
    _msgController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _handleSend() {
    final text = _msgController.text.trim();
    final code = _codeController.text.trim();
    if (text.isEmpty && code.isEmpty) return;

    ref.read(mentorControllerProvider.notifier).sendUserMessage(
          message: text,
          codeSnippet: code.isNotEmpty ? code : null,
        );

    _msgController.clear();
    _codeController.clear();
    setState(() => _showCodeInput = false);
  }

  @override
  Widget build(BuildContext context) {
    final activeMode = ref.watch(mentorModeProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: SkillBridgeColors.surfaceCard,
        border: Border(top: BorderSide(color: SkillBridgeColors.borderGlass)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const Text('Mode:', style: TextStyle(color: SkillBridgeColors.textSecondary, fontSize: 12)),
                const SizedBox(width: 8),
                _buildModeChip('General', MentorMode.general, activeMode),
                const SizedBox(width: 6),
                _buildModeChip('Code Review', MentorMode.codeReview, activeMode),
                const SizedBox(width: 6),
                _buildModeChip('Debug Stack', MentorMode.debug, activeMode),
                const SizedBox(width: 6),
                _buildModeChip('Architecture RAG', MentorMode.architecture, activeMode),
              ],
            ),
          ),
          if (_showCodeInput) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _codeController,
              maxLines: 4,
              style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 12, color: Color(0xFF67E8F9)),
              decoration: InputDecoration(
                hintText: 'Paste code snippet or diff to debug/review...',
                filled: true,
                fillColor: SkillBridgeColors.obsidianBackground,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.all(10),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  _showCodeInput ? Icons.code_off : Icons.code,
                  color: _showCodeInput ? Color(0xFF67E8F9) : SkillBridgeColors.textSecondary,
                ),
                tooltip: 'Attach Monospace Code Snippet',
                onPressed: () => setState(() => _showCodeInput = !_showCodeInput),
              ),
              Expanded(
                child: TextField(
                  controller: _msgController,
                  style: SkillBridgeTypography.textTheme.bodyLarge,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _handleSend(),
                  decoration: InputDecoration(
                    hintText: 'Ask Gemini 2.5 Pro anything about your code, bdapps API, or Riverpod...',
                    filled: true,
                    fillColor: SkillBridgeColors.obsidianBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _handleSend,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: SkillBridgeColors.accentIndigo,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.send, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeChip(String label, MentorMode mode, MentorMode activeMode) {
    final isSelected = mode == activeMode;
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      selected: isSelected,
      onSelected: (val) {
        if (val) ref.read(mentorModeProvider.notifier).state = mode;
      },
      selectedColor: SkillBridgeColors.accentIndigo.withOpacity(0.3),
      backgroundColor: SkillBridgeColors.obsidianBackground,
      labelStyle: TextStyle(
        color: isSelected ? SkillBridgeColors.accentIndigo : SkillBridgeColors.textSecondary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}
