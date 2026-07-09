import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_button.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_card.dart';
import 'package:skillbridge_ai/features/showcase/domain/entities/project_showcase_entity.dart';
import 'package:skillbridge_ai/features/showcase/presentation/controllers/showcase_controller.dart';

class ProjectShowcaseCard extends ConsumerWidget {
  const ProjectShowcaseCard({required this.project, super.key});

  final ProjectShowcaseEntity project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SkillBridgeCard(
      topAccentColor: project.aiMatchPercentage != null && project.aiMatchPercentage! >= 90
          ? SkillBridgeColors.bdappsEmerald
          : null,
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
                      project.authorName.isNotEmpty ? project.authorName.substring(0, 1).toUpperCase() : 'P',
                      style: const TextStyle(color: SkillBridgeColors.accentIndigo, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.authorName, style: SkillBridgeTypography.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                      Text(project.authorRole, style: SkillBridgeTypography.textTheme.bodySmall?.copyWith(fontSize: 11)),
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
                    const Icon(Icons.auto_graph, color: SkillBridgeColors.streakAmber, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${project.aiPortfolioScore} AI Score',
                      style: const TextStyle(color: SkillBridgeColors.streakAmber, fontWeight: FontWeight.bold, fontSize: 11),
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
                child: Text(project.title, style: SkillBridgeTypography.textTheme.titleMedium?.copyWith(fontSize: 17)),
              ),
              if (project.lookingForCoFounders)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: SkillBridgeColors.bdappsEmerald.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    '🤝 SEEKING TEAMMATES',
                    style: TextStyle(color: SkillBridgeColors.bdappsEmerald, fontWeight: FontWeight.bold, fontSize: 10),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(project.description, style: SkillBridgeTypography.textTheme.bodyMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: project.techStack.map((tech) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: SkillBridgeColors.obsidianBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: SkillBridgeColors.borderGlass),
                ),
                child: Text(tech, style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 11, fontWeight: FontWeight.w600)),
              );
            }).toList(),
          ),
          if (project.aiMatchReason != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: SkillBridgeColors.bdappsEmerald.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: SkillBridgeColors.bdappsEmerald.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, color: SkillBridgeColors.bdappsEmerald, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      project.aiMatchReason!,
                      style: const TextStyle(color: SkillBridgeColors.bdappsEmerald, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (project.openRoles.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text('Open Roles Seeking Co-Founders:', style: SkillBridgeTypography.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: project.openRoles.map((role) {
                return Chip(
                  label: Text(role, style: const TextStyle(fontSize: 11, color: Colors.white)),
                  backgroundColor: SkillBridgeColors.accentIndigo.withOpacity(0.4),
                  side: BorderSide.none,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.code, size: 16, color: SkillBridgeColors.textSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Verified GitHub: ${project.githubRepoUrl}',
                  style: const TextStyle(color: SkillBridgeColors.textSecondary, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: SkillBridgeColors.borderGlass),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () => ref.read(showcaseControllerProvider.notifier).toggleUpvote(project),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        project.isUpvotedByMe ? Icons.thumb_up : Icons.thumb_up_outlined,
                        color: project.isUpvotedByMe ? SkillBridgeColors.accentIndigo : SkillBridgeColors.textSecondary,
                        size: 20,
                      ).animate(target: project.isUpvotedByMe ? 1 : 0).scale(duration: 150.ms, begin: const Offset(1, 1), end: const Offset(1.2, 1.2)),
                      const SizedBox(width: 6),
                      Text(
                        '${project.upvotesCount} Upvotes',
                        style: TextStyle(
                          color: project.isUpvotedByMe ? SkillBridgeColors.accentIndigo : SkillBridgeColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (project.lookingForCoFounders)
                SkillBridgeButton(
                  label: 'Connect & Apply as Teammate',
                  variant: SkillBridgeButtonVariant.bdappsPay,
                  icon: Icons.handshake,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('🎉 Application sent to ${project.authorName}! They will review your AI Portfolio Score.'),
                        backgroundColor: SkillBridgeColors.bdappsEmerald,
                      ),
                    );
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}
