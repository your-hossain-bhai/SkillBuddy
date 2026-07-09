import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_button.dart';
import 'package:skillbridge_ai/features/roadmap/presentation/controllers/roadmap_controller.dart';
import 'package:skillbridge_ai/features/roadmap/presentation/widgets/generate_roadmap_modal.dart';
import 'package:skillbridge_ai/features/roadmap/presentation/widgets/roadmap_milestone_node.dart';

class RoadmapScreen extends ConsumerStatefulWidget {
  const RoadmapScreen({super.key});

  @override
  ConsumerState<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends ConsumerState<RoadmapScreen> {
  int _selectedRoadmapIndex = 0;

  @override
  Widget build(BuildContext context) {
    final roadmapsAsync = ref.watch(roadmapControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.route, color: SkillBridgeColors.accentIndigo),
            const SizedBox(width: 10),
            Text('AI Adaptive Roadmaps (DAG)', style: SkillBridgeTypography.textTheme.headlineMedium?.copyWith(fontSize: 20)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (ctx) => const GenerateRoadmapModal(),
        ),
        backgroundColor: SkillBridgeColors.accentIndigo,
        icon: const Icon(Icons.auto_awesome, color: Colors.white),
        label: const Text('New AI Roadmap ✨', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: roadmapsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: SkillBridgeColors.accentIndigo)),
        error: (err, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Error loading roadmaps: $err', style: const TextStyle(color: SkillBridgeColors.errorRose)),
          ),
        ),
        data: (roadmaps) {
          if (roadmaps.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.route, size: 64, color: SkillBridgeColors.textSecondary),
                    const SizedBox(height: 16),
                    Text('No adaptive roadmaps generated yet.', style: SkillBridgeTypography.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      'Trigger Google Gemini 2.5 Pro to synthesize custom DAG milestones for your career goals.',
                      style: SkillBridgeTypography.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    SkillBridgeButton(
                      label: 'Generate First AI Roadmap ✨',
                      variant: SkillBridgeButtonVariant.primary,
                      icon: Icons.auto_awesome,
                      onPressed: () => showModalBottomSheet<bool>(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (ctx) => const GenerateRoadmapModal(),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (_selectedRoadmapIndex >= roadmaps.length) {
            _selectedRoadmapIndex = 0;
          }
          final activeRoadmap = roadmaps[_selectedRoadmapIndex];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 54,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: roadmaps.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final r = roadmaps[index];
                    final isSelected = _selectedRoadmapIndex == index;
                    return ChoiceChip(
                      label: Text(r.targetRole),
                      selected: isSelected,
                      onSelected: (val) {
                        if (val) setState(() => _selectedRoadmapIndex = index);
                      },
                      selectedColor: SkillBridgeColors.accentIndigo.withOpacity(0.3),
                      backgroundColor: SkillBridgeColors.surfaceCard,
                      labelStyle: TextStyle(
                        color: isSelected ? SkillBridgeColors.accentIndigo : SkillBridgeColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                      side: BorderSide(
                        color: isSelected ? SkillBridgeColors.accentIndigo : SkillBridgeColors.borderGlass,
                      ),
                    );
                  },
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: SkillBridgeColors.surfaceCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: SkillBridgeColors.accentIndigo.withOpacity(0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            activeRoadmap.targetRole,
                            style: SkillBridgeTypography.textTheme.titleMedium?.copyWith(fontSize: 17),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: SkillBridgeColors.bdappsEmerald.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${activeRoadmap.completionPercentage.toStringAsFixed(0)}% COMPLETED',
                            style: const TextStyle(color: SkillBridgeColors.bdappsEmerald, fontWeight: FontWeight.bold, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: activeRoadmap.completionPercentage / 100.0,
                        backgroundColor: SkillBridgeColors.obsidianBackground,
                        color: SkillBridgeColors.bdappsEmerald,
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Proficiency Tier: ${activeRoadmap.skillLevel}',
                          style: SkillBridgeTypography.textTheme.bodySmall,
                        ),
                        if (activeRoadmap.isAiGenerated)
                          const Row(
                            children: [
                              Icon(Icons.auto_awesome, size: 14, color: SkillBridgeColors.accentIndigo),
                              SizedBox(width: 4),
                              Text('Synthesized by Gemini 2.5 Pro', style: TextStyle(color: SkillBridgeColors.accentIndigo, fontSize: 11, fontWeight: FontWeight.bold)),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: SkillBridgeColors.accentIndigo,
                  backgroundColor: SkillBridgeColors.surfaceCard,
                  onRefresh: () async => ref.invalidate(roadmapControllerProvider),
                  child: ListView.builder(
                    padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 84),
                    itemCount: activeRoadmap.milestones.length,
                    itemBuilder: (context, index) {
                      return RoadmapMilestoneNode(
                        roadmapId: activeRoadmap.id,
                        milestone: activeRoadmap.milestones[index],
                        index: index,
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
