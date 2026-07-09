import 'package:skillbridge_ai/features/roadmap/domain/entities/roadmap_entity.dart';
import 'package:skillbridge_ai/features/roadmap/domain/entities/roadmap_milestone_entity.dart';

abstract class RoadmapRepository {
  Future<List<RoadmapEntity>> getUserRoadmaps({required String userId});
  Future<RoadmapEntity> generateAiRoadmap({
    required String userId,
    required String targetRole,
    required String currentSkillLevel,
  });
  Future<RoadmapEntity> updateMilestoneStatus({
    required String roadmapId,
    required String milestoneId,
    required MilestoneStatus newStatus,
  });
}
