import 'package:skillbridge_ai/features/showcase/domain/entities/project_showcase_entity.dart';

abstract class ShowcaseRepository {
  Future<List<ProjectShowcaseEntity>> getProjects({String? techFilter, bool? onlySeekingTeammates});
  Future<ProjectShowcaseEntity> createProject({
    required String userId,
    required String authorName,
    required String authorHandle,
    required String authorRole,
    required int aiPortfolioScore,
    required String title,
    required String description,
    required List<String> techStack,
    required String githubRepoUrl,
    String? liveDemoUrl,
    required bool lookingForCoFounders,
    List<String> openRoles = const [],
  });
  Future<ProjectShowcaseEntity> toggleUpvote({required String projectId, required bool currentStatus});
  Future<List<ProjectShowcaseEntity>> matchmakeWithMyProfile({required String userId});
}
