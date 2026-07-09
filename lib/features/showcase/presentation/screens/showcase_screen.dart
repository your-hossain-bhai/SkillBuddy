import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/features/showcase/presentation/controllers/showcase_controller.dart';
import 'package:skillbridge_ai/features/showcase/presentation/widgets/create_project_modal.dart';
import 'package:skillbridge_ai/features/showcase/presentation/widgets/project_showcase_card.dart';

class ShowcaseScreen extends ConsumerStatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  ConsumerState<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends ConsumerState<ShowcaseScreen> {
  final List<String> _filters = ['All', '#Flutter', '#AI', '#Backend', '#bdapps', '#pgvector'];

  @override
  Widget build(BuildContext context) {
    final projectsAsync = ref.watch(showcaseControllerProvider);
    final activeTech = ref.watch(techFilterProvider);
    final onlySeeking = ref.watch(onlySeekingTeammatesProvider);
    final isMatchmaking = ref.watch(isAiMatchmakingActiveProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.hub, color: SkillBridgeColors.accentIndigo),
            const SizedBox(width: 10),
            Text('Project Showcase & AI Matchmaking', style: SkillBridgeTypography.textTheme.headlineMedium?.copyWith(fontSize: 18)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (ctx) => const CreateProjectModal(),
        ),
        backgroundColor: SkillBridgeColors.accentIndigo,
        icon: const Icon(Icons.rocket_launch, color: Colors.white),
        label: const Text('Publish Project 🚀', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: SkillBridgeColors.surfaceCard,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          ref.read(isAiMatchmakingActiveProvider.notifier).state = !isMatchmaking;
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isMatchmaking ? SkillBridgeColors.bdappsEmerald.withOpacity(0.15) : SkillBridgeColors.obsidianBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isMatchmaking ? SkillBridgeColors.bdappsEmerald : SkillBridgeColors.borderGlass,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.auto_awesome, color: isMatchmaking ? SkillBridgeColors.bdappsEmerald : SkillBridgeColors.textSecondary, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                '🎯 AI Matchmaking with My Profile',
                                style: TextStyle(
                                  color: isMatchmaking ? SkillBridgeColors.bdappsEmerald : SkillBridgeColors.textSecondary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilterChip(
                      label: const Text('🤝 Seeking Teammates', style: TextStyle(fontSize: 11)),
                      selected: onlySeeking,
                      onSelected: (val) => ref.read(onlySeekingTeammatesProvider.notifier).state = val,
                      selectedColor: SkillBridgeColors.accentIndigo.withOpacity(0.3),
                      backgroundColor: SkillBridgeColors.obsidianBackground,
                    ),
                  ],
                ),
                if (!isMatchmaking) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                        final tag = _filters[index];
                        final isSelected = activeTech == tag;
                        return ChoiceChip(
                          label: Text(tag, style: const TextStyle(fontSize: 11)),
                          selected: isSelected,
                          onSelected: (val) {
                            if (val) ref.read(techFilterProvider.notifier).state = tag;
                          },
                          selectedColor: SkillBridgeColors.accentIndigo.withOpacity(0.3),
                          backgroundColor: SkillBridgeColors.obsidianBackground,
                          labelStyle: TextStyle(
                            color: isSelected ? SkillBridgeColors.accentIndigo : SkillBridgeColors.textSecondary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: projectsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: SkillBridgeColors.accentIndigo)),
              error: (err, stack) => Center(child: Text('Error loading projects: $err', style: const TextStyle(color: SkillBridgeColors.errorRose))),
              data: (projects) {
                if (projects.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No projects found matching your filter. Be the first to publish an engineering showcase today!'),
                    ),
                  );
                }
                return RefreshIndicator(
                  color: SkillBridgeColors.accentIndigo,
                  backgroundColor: SkillBridgeColors.surfaceCard,
                  onRefresh: () async => ref.invalidate(showcaseControllerProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 84),
                    itemCount: projects.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) => ProjectShowcaseCard(project: projects[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
