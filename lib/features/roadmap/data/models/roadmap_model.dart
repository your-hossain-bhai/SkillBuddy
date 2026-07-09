import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:skillbridge_ai/features/roadmap/data/models/roadmap_milestone_model.dart';
import 'package:skillbridge_ai/features/roadmap/domain/entities/roadmap_entity.dart';

part 'roadmap_model.g.dart';

@JsonSerializable(explicitToJson: true)
class RoadmapModel {
  RoadmapModel({
    required this.id,
    required this.userId,
    required this.targetRole,
    required this.skillLevel,
    required this.milestones,
    required this.createdAt,
    this.isAiGenerated = true,
  });

  factory RoadmapModel.fromJson(Map<String, dynamic> json) => _$RoadmapModelFromJson(json);

  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'target_role')
  final String targetRole;
  @JsonKey(name: 'skill_level')
  final String skillLevel;
  final List<RoadmapMilestoneModel> milestones;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'is_ai_generated')
  final bool isAiGenerated;

  Map<String, dynamic> toJson() => _$RoadmapModelToJson(this);

  RoadmapEntity toEntity() => RoadmapEntity(
        id: id,
        userId: userId,
        targetRole: targetRole,
        skillLevel: skillLevel,
        milestones: milestones.map((m) => m.toEntity()).toList(),
        createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
        isAiGenerated: isAiGenerated,
      );

  factory RoadmapModel.fromEntity(RoadmapEntity entity) => RoadmapModel(
        id: entity.id,
        userId: entity.userId,
        targetRole: entity.targetRole,
        skillLevel: entity.skillLevel,
        milestones: entity.milestones.map((m) => RoadmapMilestoneModel.fromEntity(m)).toList(),
        createdAt: entity.createdAt.toIso8601String(),
        isAiGenerated: entity.isAiGenerated,
      );
}
