import 'package:freezed_annotation/freezed_annotation.dart';

part 'roadmap_milestone_entity.freezed.dart';

enum MilestoneStatus { pending, inProgress, completed }

@freezed
class RoadmapMilestoneEntity with _$RoadmapMilestoneEntity {
  const factory RoadmapMilestoneEntity({
    required String id,
    required String title,
    required String description,
    required MilestoneStatus status,
    required int estimatedDays,
    @Default([]) List<String> prerequisites,
    @Default([]) List<String> recommendedResources,
    String? verificationTask,
  }) = _RoadmapMilestoneEntity;
}
