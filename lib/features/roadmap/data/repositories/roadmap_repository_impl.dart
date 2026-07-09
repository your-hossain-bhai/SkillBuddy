import 'package:skillbridge_ai/features/roadmap/data/datasources/roadmap_remote_data_source.dart';
import 'package:skillbridge_ai/features/roadmap/domain/entities/roadmap_entity.dart';
import 'package:skillbridge_ai/features/roadmap/domain/entities/roadmap_milestone_entity.dart';
import 'package:skillbridge_ai/features/roadmap/domain/repositories/roadmap_repository.dart';

class RoadmapRepositoryImpl implements RoadmapRepository {
  RoadmapRepositoryImpl(this._remoteDataSource);

  final RoadmapRemoteDataSource _remoteDataSource;

  @override
  Future<List<RoadmapEntity>> getUserRoadmaps({required String userId}) async {
    final models = await _remoteDataSource.getRoadmaps(userId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<RoadmapEntity> generateAiRoadmap({
    required String userId,
    required String targetRole,
    required String currentSkillLevel,
  }) async {
    final generatedModel = await _remoteDataSource.generateRoadmap(
      userId: userId,
      targetRole: targetRole,
      currentSkillLevel: currentSkillLevel,
    );
    return generatedModel.toEntity();
  }

  @override
  Future<RoadmapEntity> updateMilestoneStatus({
    required String roadmapId,
    required String milestoneId,
    required MilestoneStatus newStatus,
  }) async {
    final updatedModel = await _remoteDataSource.updateMilestone(
      roadmapId: roadmapId,
      milestoneId: milestoneId,
      newStatus: newStatus.name.toUpperCase(),
    );
    return updatedModel.toEntity();
  }
}
