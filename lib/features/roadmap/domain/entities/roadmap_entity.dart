import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:skillbridge_ai/features/roadmap/domain/entities/roadmap_milestone_entity.dart';

part 'roadmap_entity.freezed.dart';

@freezed
class RoadmapEntity with _$RoadmapEntity {
  const RoadmapEntity._();

  const factory RoadmapEntity({
    required String id,
    required String userId,
    required String targetRole,
    required String skillLevel,
    required List<RoadmapMilestoneEntity> milestones,
    required DateTime createdAt,
    @Default(false) bool isAiGenerated,
  }) = _RoadmapEntity;

  /// Calculates real-time completion percentage across all DAG milestones (`0.0 to 100.0`).
  double get completionPercentage {
    if (milestones.isEmpty) return 0.0;
    final completedCount = milestones.where((m) => m.status == MilestoneStatus.completed).length;
    return (completedCount / milestones.length) * 100.0;
  }
}
