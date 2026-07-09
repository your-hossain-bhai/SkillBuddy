import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_button.dart';
import 'package:skillbridge_ai/features/showcase/presentation/controllers/showcase_controller.dart';

class CreateProjectModal extends ConsumerStatefulWidget {
  const CreateProjectModal({super.key});

  @override
  ConsumerState<CreateProjectModal> createState() => _CreateProjectModalState();
}

class _CreateProjectModalState extends ConsumerState<CreateProjectModal> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _githubController = TextEditingController();
  final _demoController = TextEditingController();
  final _rolesController = TextEditingController();
  bool _seekingCoFounders = true;
  bool _isPublishing = false;

  final List<String> _selectedTech = ['#Flutter', '#CleanArchitecture', '#bdapps'];
  final List<String> _availableTech = ['#Flutter', '#AI', '#Backend', '#CleanArchitecture', '#Riverpod', '#Supabase', '#pgvector', '#bdapps'];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _githubController.dispose();
    _demoController.dispose();
    _rolesController.dispose();
    super.dispose();
  }

  Future<void> _handlePublish() async {
    if (_titleController.text.trim().isEmpty || _githubController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide at least a project title and GitHub code repository URL.')),
      );
      return;
    }

    setState(() => _isPublishing = true);
    try {
      final roles = _rolesController.text.trim().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      await ref.read(showcaseControllerProvider.notifier).publishProject(
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            techStack: _selectedTech,
            githubRepoUrl: _githubController.text.trim(),
            liveDemoUrl: _demoController.text.trim(),
            lookingForCoFounders: _seekingCoFounders,
            openRoles: roles,
          );
      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🚀 Project published to Showcase! Gemini 2.5 Pro is indexing for AI Matchmaking.'),
            backgroundColor: SkillBridgeColors.bdappsEmerald,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to publish showcase: $e')));
      }
    } finally {
      if (mounted) setState(() => _isPublishing = false);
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
                    const Icon(Icons.rocket_launch, color: SkillBridgeColors.accentIndigo, size: 24),
                    const SizedBox(width: 10),
                    Text(
                      'Publish Verified Showcase',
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
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              style: SkillBridgeTypography.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Project Title',
                hintText: 'e.g. SkillBridge AI Mobile App & Carrier Gateway',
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
                labelText: 'Executive Summary & Problem Solved',
                hintText: 'Describe the architecture and real-world utility...',
                filled: true,
                fillColor: SkillBridgeColors.obsidianBackground,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            Text('Tech Stack Tags (Select all that apply):', style: SkillBridgeTypography.textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _availableTech.map((tech) {
                final isSelected = _selectedTech.contains(tech);
                return FilterChip(
                  label: Text(tech, style: const TextStyle(fontSize: 11)),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedTech.add(tech);
                      } else {
                        _selectedTech.remove(tech);
                      }
                    });
                  },
                  selectedColor: SkillBridgeColors.accentIndigo.withOpacity(0.3),
                  backgroundColor: SkillBridgeColors.obsidianBackground,
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _githubController,
              style: SkillBridgeTypography.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Verified GitHub Repository URL *',
                hintText: 'https://github.com/skillbridge-ai/mobile-app',
                filled: true,
                fillColor: SkillBridgeColors.obsidianBackground,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _demoController,
              style: SkillBridgeTypography.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Live Demo or Play Store Link (Optional)',
                hintText: 'https://skillbridge.ai/demo',
                filled: true,
                fillColor: SkillBridgeColors.obsidianBackground,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              title: const Text('🤝 Seeking Co-Founders & Teammates?', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Enable AI Matchmaking so developers with complementary skill vectors can apply.', style: TextStyle(fontSize: 12)),
              value: _seekingCoFounders,
              activeColor: SkillBridgeColors.bdappsEmerald,
              onChanged: (val) => setState(() => _seekingCoFounders = val),
            ),
            if (_seekingCoFounders) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _rolesController,
                style: SkillBridgeTypography.textTheme.bodyLarge,
                decoration: InputDecoration(
                  labelText: 'Open Roles Needed (Comma-Separated)',
                  hintText: 'e.g. Senior Mobile Lead, RAG Specialist, UI Designer',
                  filled: true,
                  fillColor: SkillBridgeColors.obsidianBackground,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
            const SizedBox(height: 24),
            SkillBridgeButton(
              label: 'Publish Project & Index for AI Matchmaking 🚀',
              variant: SkillBridgeButtonVariant.primary,
              icon: Icons.rocket,
              isLoading: _isPublishing,
              onPressed: _handlePublish,
            ),
          ],
        ),
      ),
    );
  }
}
