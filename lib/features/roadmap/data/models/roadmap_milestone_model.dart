import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:skillbridge_ai/features/roadmap/domain/entities/roadmap_milestone_entity.dart';

part 'roadmap_milestone_model.g.dart';

@JsonSerializable()
class RoadmapMilestoneModel {
  RoadmapMilestoneModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.estimatedDays,
    this.prerequisites = const [],
    this.recommendedResources = const [],
    this.verificationTask,
  });

  factory RoadmapMilestoneModel.fromJson(Map<String, dynamic> json) =>
      _$RoadmapMilestoneModelFromJson(json);

  final String id;
  final String title;
  final String description;
  final String status;
  @JsonKey(name: 'estimated_days')
  final int estimatedDays;
  final List<String> prerequisites;
  @JsonKey(name: 'recommended_resources')
  final List<String> recommendedResources;
  @JsonKey(name: 'verification_task')
  final String? verificationTask;

  Map<String, dynamic> toJson() => _$RoadmapMilestoneModelToJson(this);

  MilestoneStatus toStatusEnum() {
    switch (status.toUpperCase()) {
      case 'COMPLETED':
        return MilestoneStatus.completed;
      case 'IN_PROGRESS':
      case 'INPROGRESS':
        return MilestoneStatus.inProgress;
      default:
        return MilestoneStatus.pending;
    }
  }

  RoadmapMilestoneEntity toEntity() => RoadmapMilestoneEntity(
        id: id,
        title: title,
        description: description,
        status: toStatusEnum(),
        estimatedDays: estimatedDays,
        prerequisites: prerequisites,
        recommendedResources: recommendedResources,
        verificationTask: verificationTask,
      );

  factory RoadmapMilestoneModel.fromEntity(RoadmapMilestoneEntity entity) => RoadmapMilestoneModel(
        id: entity.id,
        title: entity.title,
        description: entity.description,
        status: entity.status.name.toUpperCase(),
        estimatedDays: entity.estimatedDays,
        prerequisites: entity.prerequisites,
        recommendedResources: entity.recommendedResources,
        verificationTask: entity.verificationTask,
      );
}
