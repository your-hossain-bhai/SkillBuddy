import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/features/feed/presentation/controllers/feed_controller.dart';
import 'package:skillbridge_ai/features/feed/presentation/widgets/check_in_post_card.dart';
import 'package:skillbridge_ai/features/feed/presentation/widgets/create_check_in_modal.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  final List<String> _filters = ['All', '#Flutter', '#AI', '#Backend', '#SystemDesign'];
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final feedAsync = ref.watch(feedControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.dynamic_feed, color: SkillBridgeColors.accentIndigo),
            const SizedBox(width: 10),
            Text('Daily Accountability Feed', style: SkillBridgeTypography.textTheme.headlineMedium?.copyWith(fontSize: 20)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showModalBottomSheet<bool>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (ctx) => const CreateCheckInModal(),
        ),
        backgroundColor: SkillBridgeColors.accentIndigo,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Check-In 🔥', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final tag = _filters[index];
                final isSelected = _selectedFilter == tag;
                return ChoiceChip(
                  label: Text(tag),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) {
                      setState(() => _selectedFilter = tag);
                      ref.read(feedControllerProvider.notifier).setTagFilter(tag);
                    }
                  },
                  selectedColor: SkillBridgeColors.accentIndigo.withOpacity(0.3),
                  backgroundColor: SkillBridgeColors.surfaceCard,
                  labelStyle: TextStyle(
                    color: isSelected ? SkillBridgeColors.accentIndigo : SkillBridgeColors.textSecondary,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  side: BorderSide(
                    color: isSelected ? SkillBridgeColors.accentIndigo : SkillBridgeColors.borderGlass,
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: feedAsync.when(
              loading: () => const Center(child: CircularProgressIndicator(color: SkillBridgeColors.accentIndigo)),
              error: (err, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Error loading feed: $err', style: const TextStyle(color: SkillBridgeColors.errorRose)),
                ),
              ),
              data: (posts) {
                if (posts.isEmpty) {
                  return const Center(
                    child: Text('No check-ins found in this category. Be the first to check in today!'),
                  );
                }
                return RefreshIndicator(
                  color: SkillBridgeColors.accentIndigo,
                  backgroundColor: SkillBridgeColors.surfaceCard,
                  onRefresh: () async => ref.invalidate(feedControllerProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 84),
                    itemCount: posts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) => CheckInPostCard(post: posts[index]),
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
