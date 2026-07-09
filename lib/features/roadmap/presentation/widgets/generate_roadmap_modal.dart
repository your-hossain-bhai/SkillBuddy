import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_button.dart';
import 'package:skillbridge_ai/features/roadmap/presentation/controllers/roadmap_controller.dart';

class GenerateRoadmapModal extends ConsumerStatefulWidget {
  const GenerateRoadmapModal({super.key});

  @override
  ConsumerState<GenerateRoadmapModal> createState() => _GenerateRoadmapModalState();
}

class _GenerateRoadmapModalState extends ConsumerState<GenerateRoadmapModal> {
  final _roleController = TextEditingController(text: 'Senior Flutter & Clean Architecture Engineer');
  String _selectedLevel = 'Intermediate';
  bool _isGenerating = false;

  final List<String> _levels = ['Beginner', 'Intermediate', 'Advanced', 'Staff / Principal'];
  final List<String> _presets = [
    'Senior Flutter & Clean Architecture Engineer',
    'AI & LLM Orchestration Specialist',
    'Full-Stack Supabase & Postgres Architect',
    'FinTech & Carrier Billing Integration Lead',
  ];

  @override
  void dispose() {
    _roleController.dispose();
    super.dispose();
  }

  Future<void> _handleGenerate() async {
    if (_roleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter or select a target engineering role.')),
      );
      return;
    }

    setState(() => _isGenerating = true);
    try {
      await ref.read(roadmapControllerProvider.notifier).generateNewRoadmap(
            targetRole: _roleController.text.trim(),
            skillLevel: _selectedLevel,
          );
      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✨ Gemini 2.5 Pro successfully generated your adaptive DAG roadmap!'),
            backgroundColor: SkillBridgeColors.bdappsEmerald,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('AI Generation failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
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
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: SkillBridgeColors.accentIndigo.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.auto_awesome, color: SkillBridgeColors.accentIndigo, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'AI Adaptive Roadmap Generator',
                      style: SkillBridgeTypography.textTheme.headlineMedium?.copyWith(fontSize: 19),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: SkillBridgeColors.textSecondary),
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Powered by Google Gemini 2.5 Pro via Supabase Edge Functions. We synthesize custom DAG milestones with explicit prerequisites tailored to your career goals.',
              style: SkillBridgeTypography.textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            Text('Curated Engineering Presets:', style: SkillBridgeTypography.textTheme.titleMedium?.copyWith(fontSize: 14)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _presets.map((preset) {
                final isSelected = _roleController.text == preset;
                return ChoiceChip(
                  label: Text(preset, style: const TextStyle(fontSize: 12)),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) setState(() => _roleController.text = preset);
                  },
                  selectedColor: SkillBridgeColors.accentIndigo.withOpacity(0.3),
                  backgroundColor: SkillBridgeColors.obsidianBackground,
                  labelStyle: TextStyle(
                    color: isSelected ? SkillBridgeColors.accentIndigo : SkillBridgeColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _roleController,
              style: SkillBridgeTypography.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Target Career Goal / Engineering Role',
                filled: true,
                fillColor: SkillBridgeColors.obsidianBackground,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedLevel,
              dropdownColor: SkillBridgeColors.surfaceCard,
              style: SkillBridgeTypography.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Current Proficiency Tier',
                filled: true,
                fillColor: SkillBridgeColors.obsidianBackground,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: _levels
                  .map((l) => DropdownMenuItem(value: l, child: Text(l, style: const TextStyle(color: SkillBridgeColors.accentIndigo))))
                  .toList(),
              onChanged: (val) => setState(() => _selectedLevel = val ?? 'Intermediate'),
            ),
            const SizedBox(height: 24),
            SkillBridgeButton(
              label: 'Generate Adaptive DAG Roadmap ✨',
              variant: SkillBridgeButtonVariant.primary,
              icon: Icons.hub,
              isLoading: _isGenerating,
              onPressed: _handleGenerate,
            ),
          ],
        ),
      ),
    );
  }
}
