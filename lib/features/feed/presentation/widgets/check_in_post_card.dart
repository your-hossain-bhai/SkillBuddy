import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_card.dart';
import 'package:skillbridge_ai/features/feed/domain/entities/check_in_post_entity.dart';
import 'package:skillbridge_ai/features/feed/presentation/controllers/feed_controller.dart';

class CheckInPostCard extends ConsumerWidget {
  const CheckInPostCard({required this.post, super.key});

  final CheckInPostEntity post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SkillBridgeCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: SkillBridgeColors.accentIndigo.withOpacity(0.2),
                    child: Text(
                      post.authorName.isNotEmpty ? post.authorName.substring(0, 1).toUpperCase() : 'D',
                      style: const TextStyle(
                        color: SkillBridgeColors.accentIndigo,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.authorName,
                        style: SkillBridgeTypography.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '@${post.authorHandle}',
                        style: SkillBridgeTypography.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: SkillBridgeColors.streakAmber.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: SkillBridgeColors.streakAmber.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_fire_department, color: SkillBridgeColors.streakAmber, size: 16),
                    const SizedBox(width: 4),
                    Text(
                      '${post.authorStreak}d Streak',
                      style: const TextStyle(
                        color: SkillBridgeColors.streakAmber,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  post.title,
                  style: SkillBridgeTypography.textTheme.titleMedium?.copyWith(fontSize: 16),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: SkillBridgeColors.obsidianBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: SkillBridgeColors.borderGlass),
                ),
                child: Text(
                  post.tag,
                  style: const TextStyle(
                    color: SkillBridgeColors.accentIndigo,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            post.description,
            style: SkillBridgeTypography.textTheme.bodyMedium,
          ),
          if (post.codeSnippet != null && post.codeSnippet!.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: SkillBridgeColors.obsidianBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: SkillBridgeColors.borderGlass),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Text(
                  post.codeSnippet!,
                  style: const TextStyle(
                    fontFamily: 'JetBrains Mono',
                    color: Color(0xFF67E8F9),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
          if (post.githubPrUrl != null && post.githubPrUrl!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.code, size: 16, color: SkillBridgeColors.bdappsEmerald),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Verified Commit/PR: ${post.githubPrUrl!}',
                    style: const TextStyle(color: SkillBridgeColors.bdappsEmerald, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          const Divider(color: SkillBridgeColors.borderGlass),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () => ref.read(feedControllerProvider.notifier).toggleUpvote(post),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        post.isUpvotedByMe ? Icons.favorite : Icons.favorite_border,
                        color: post.isUpvotedByMe ? SkillBridgeColors.errorRose : SkillBridgeColors.textSecondary,
                        size: 20,
                      ).animate(target: post.isUpvotedByMe ? 1 : 0).scale(duration: 150.ms, begin: const Offset(1, 1), end: const Offset(1.2, 1.2)),
                      const SizedBox(width: 6),
                      Text(
                        '${post.upvotesCount}',
                        style: TextStyle(
                          color: post.isUpvotedByMe ? SkillBridgeColors.errorRose : SkillBridgeColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.mode_comment_outlined, color: SkillBridgeColors.textSecondary, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    '${post.commentsCount} Comments',
                    style: SkillBridgeTypography.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
