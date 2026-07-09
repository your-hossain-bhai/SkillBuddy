import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_button.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_card.dart';
import 'package:skillbridge_ai/features/roadmap/domain/entities/roadmap_milestone_entity.dart';
import 'package:skillbridge_ai/features/roadmap/presentation/controllers/roadmap_controller.dart';

class RoadmapMilestoneNode extends ConsumerWidget {
  const RoadmapMilestoneNode({
    required this.roadmapId,
    required this.milestone,
    required this.index,
    super.key,
  });

  final String roadmapId;
  final RoadmapMilestoneEntity milestone;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (milestone.status) {
      case MilestoneStatus.completed:
        statusColor = SkillBridgeColors.bdappsEmerald;
        statusIcon = Icons.check_circle;
        statusText = 'COMPLETED';
        break;
      case MilestoneStatus.inProgress:
        statusColor = SkillBridgeColors.accentIndigo;
        statusIcon = Icons.pending_actions;
        statusText = 'IN PROGRESS';
        break;
      case MilestoneStatus.pending:
        statusColor = SkillBridgeColors.textSecondary;
        statusIcon = Icons.radio_button_unchecked;
        statusText = 'PENDING';
        break;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Stack(
        children: [
          // Vertical DAG connector line
          Positioned(
            left: 28,
            top: 48,
            bottom: -20,
            child: Container(
              width: 2,
              color: milestone.status == MilestoneStatus.completed
                  ? SkillBridgeColors.bdappsEmerald
                  : SkillBridgeColors.borderGlass,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: statusColor, width: 2),
                  boxShadow: milestone.status == MilestoneStatus.inProgress
                      ? [BoxShadow(color: statusColor.withOpacity(0.4), blurRadius: 12)]
                      : [],
                ),
                child: Center(
                  child: Icon(statusIcon, color: statusColor, size: 26),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SkillBridgeCard(
                  topAccentColor: milestone.status != MilestoneStatus.pending ? statusColor : null,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Node #${index + 1} • $statusText',
                              style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
                            ),
                          ),
                          Text(
                            '⏱️ ~${milestone.estimatedDays} Days',
                            style: SkillBridgeTypography.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        milestone.title,
                        style: SkillBridgeTypography.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        milestone.description,
                        style: SkillBridgeTypography.textTheme.bodyMedium,
                      ),
                      if (milestone.prerequisites.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.account_tree_outlined, size: 16, color: SkillBridgeColors.textSecondary),
                            const SizedBox(width: 6),
                            Text(
                              'Prerequisites required: ${milestone.prerequisites.join(", ")}',
                              style: SkillBridgeTypography.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                      if (milestone.recommendedResources.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: milestone.recommendedResources.map((res) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: SkillBridgeColors.obsidianBackground,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: SkillBridgeColors.borderGlass),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.bookmark, size: 14, color: SkillBridgeColors.accentIndigo),
                                  const SizedBox(width: 6),
                                  Text(res, style: const TextStyle(color: SkillBridgeColors.textPrimary, fontSize: 12)),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      if (milestone.verificationTask != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: SkillBridgeColors.obsidianBackground,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: SkillBridgeColors.borderGlass),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified, size: 18, color: Color(0xFF67E8F9)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Verification Task: ${milestone.verificationTask}',
                                  style: const TextStyle(color: Color(0xFF67E8F9), fontSize: 12, fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          if (milestone.status != MilestoneStatus.completed)
                            Expanded(
                              child: SkillBridgeButton(
                                label: milestone.status == MilestoneStatus.pending
                                    ? 'Start Node Task (Mark In Progress)'
                                    : 'Complete Node Verification Task',
                                variant: milestone.status == MilestoneStatus.pending
                                    ? SkillBridgeButtonVariant.secondary
                                    : SkillBridgeButtonVariant.bdappsPay,
                                icon: milestone.status == MilestoneStatus.pending ? Icons.play_arrow : Icons.check_circle,
                                onPressed: () {
                                  final targetStatus = milestone.status == MilestoneStatus.pending
                                      ? MilestoneStatus.inProgress
                                      : MilestoneStatus.completed;
                                  ref.read(roadmapControllerProvider.notifier).updateMilestoneStatus(
                                        roadmapId: roadmapId,
                                        milestoneId: milestone.id,
                                        newStatus: targetStatus,
                                      );
                                },
                              ),
                            )
                          else
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: SkillBridgeColors.bdappsEmerald.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: SkillBridgeColors.bdappsEmerald.withOpacity(0.3)),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_circle, color: SkillBridgeColors.bdappsEmerald, size: 18),
                                    SizedBox(width: 8),
                                    Text(
                                      'Node Completed & Verified',
                                      style: TextStyle(color: SkillBridgeColors.bdappsEmerald, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 250.ms).slideX(begin: 0.05, end: 0);
  }
}
