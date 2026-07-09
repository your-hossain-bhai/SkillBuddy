import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_button.dart';
import 'package:skillbridge_ai/features/auth/presentation/controllers/auth_controller.dart';
import 'package:skillbridge_ai/features/feed/presentation/controllers/feed_controller.dart';

class CreateCheckInModal extends ConsumerStatefulWidget {
  const CreateCheckInModal({super.key});

  @override
  ConsumerState<CreateCheckInModal> createState() => _CreateCheckInModalState();
}

class _CreateCheckInModalState extends ConsumerState<CreateCheckInModal> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _codeController = TextEditingController();
  final _prController = TextEditingController();
  String _selectedTag = '#Flutter';
  bool _isSubmitting = false;

  final List<String> _tags = ['#Flutter', '#AI', '#Backend', '#SystemDesign', '#Algorithms'];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _codeController.dispose();
    _prController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_titleController.text.trim().isEmpty || _descController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide at least a title and check-in summary.')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    final user = ref.read(authControllerProvider).value;

    try {
      await ref.read(feedControllerProvider.notifier).submitCheckIn(
            userId: user?.id ?? 'usr_dev',
            authorName: user?.fullName ?? 'Bangladeshi Developer',
            authorHandle: user?.username ?? 'dev_handle',
            authorStreak: (user?.currentStreak ?? 1) + 1,
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            tag: _selectedTag,
            codeSnippet: _codeController.text.trim(),
            githubPrUrl: _prController.text.trim(),
          );
      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🔥 Daily Check-In verified! Streak incremented successfully.'),
            backgroundColor: SkillBridgeColors.bdappsEmerald,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Submission failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 28,
        bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      decoration: const BoxDecoration(
        color: SkillBridgeColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: SkillBridgeColors.accentIndigo, width: 2)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.local_fire_department, color: SkillBridgeColors.streakAmber, size: 26),
                    const SizedBox(width: 8),
                    Text(
                      'Verify Daily Check-In',
                      style: SkillBridgeTypography.textTheme.headlineMedium?.copyWith(fontSize: 20),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: SkillBridgeColors.textSecondary),
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              style: SkillBridgeTypography.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Check-In Title',
                hintText: 'e.g. Added Riverpod Providers & Supabase Auth',
                filled: true,
                fillColor: SkillBridgeColors.obsidianBackground,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _descController,
              maxLines: 3,
              style: SkillBridgeTypography.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Engineering Notes / Problems Solved',
                hintText: 'Describe what you learned or refactored today...',
                filled: true,
                fillColor: SkillBridgeColors.obsidianBackground,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _selectedTag,
              dropdownColor: SkillBridgeColors.surfaceCard,
              style: SkillBridgeTypography.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Category Tag',
                filled: true,
                fillColor: SkillBridgeColors.obsidianBackground,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: _tags
                  .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(color: SkillBridgeColors.accentIndigo))))
                  .toList(),
              onChanged: (val) => setState(() => _selectedTag = val ?? '#Flutter'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _codeController,
              maxLines: 4,
              style: const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 13, color: Color(0xFF67E8F9)),
              decoration: InputDecoration(
                labelText: 'Code Snippet / Diff (Optional Monospace Verification)',
                hintText: 'final provider = FutureProvider<void>((ref) async {...});',
                filled: true,
                fillColor: SkillBridgeColors.obsidianBackground,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _prController,
              style: SkillBridgeTypography.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'GitHub PR or Commit URL (Optional)',
                hintText: 'https://github.com/username/project/pull/1',
                filled: true,
                fillColor: SkillBridgeColors.obsidianBackground,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 24),
            SkillBridgeButton(
              label: 'Verify Check-In & Boost Streak 🔥',
              variant: SkillBridgeButtonVariant.primary,
              icon: Icons.check,
              isLoading: _isSubmitting,
              onPressed: _handleSubmit,
            ),
          ],
        ),
      ),
    );
  }
}
