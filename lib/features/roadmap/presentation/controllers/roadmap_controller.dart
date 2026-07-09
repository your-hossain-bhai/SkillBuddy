import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:skillbridge_ai/core/network/dio_client.dart';
import 'package:skillbridge_ai/features/roadmap/data/datasources/roadmap_remote_data_source.dart';
import 'package:skillbridge_ai/features/roadmap/data/repositories/roadmap_repository_impl.dart';
import 'package:skillbridge_ai/features/roadmap/domain/entities/roadmap_entity.dart';
import 'package:skillbridge_ai/features/roadmap/domain/entities/roadmap_milestone_entity.dart';
import 'package:skillbridge_ai/features/roadmap/domain/repositories/roadmap_repository.dart';

part 'roadmap_controller.g.dart';

@riverpod
RoadmapRepository roadmapRepository(Ref ref) {
  final dio = ref.watch(dioClientProvider);
  final box = Hive.box<String>('skillbridge_local_cache');
  final dataSource = RoadmapRemoteDataSourceImpl(dio, box);
  return RoadmapRepositoryImpl(dataSource);
}

@riverpod
class RoadmapController extends _$RoadmapController {
  @override
  FutureOr<List<RoadmapEntity>> build() async {
    final repository = ref.read(roadmapRepositoryProvider);
    return await repository.getUserRoadmaps(userId: 'usr_dev');
  }

  Future<RoadmapEntity> generateNewRoadmap({
    required String targetRole,
    required String skillLevel,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(roadmapRepositoryProvider);
    try {
      final newRoadmap = await repository.generateAiRoadmap(
        userId: 'usr_dev',
        targetRole: targetRole,
        currentSkillLevel: skillLevel,
      );
      final currentList = await repository.getUserRoadmaps(userId: 'usr_dev');
      state = AsyncData(currentList);
      return newRoadmap;
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }

  Future<void> updateMilestoneStatus({
    required String roadmapId,
    required String milestoneId,
    required MilestoneStatus newStatus,
  }) async {
    final repository = ref.read(roadmapRepositoryProvider);
    await repository.updateMilestoneStatus(
      roadmapId: roadmapId,
      milestoneId: milestoneId,
      newStatus: newStatus,
    );
    final updatedList = await repository.getUserRoadmaps(userId: 'usr_dev');
    state = AsyncData(updatedList);
  }
}
