import 'package:skillbridge_ai/features/showcase/data/datasources/showcase_remote_data_source.dart';
import 'package:skillbridge_ai/features/showcase/data/models/project_showcase_model.dart';
import 'package:skillbridge_ai/features/showcase/domain/entities/project_showcase_entity.dart';
import 'package:skillbridge_ai/features/showcase/domain/repositories/showcase_repository.dart';

class ShowcaseRepositoryImpl implements ShowcaseRepository {
  ShowcaseRepositoryImpl(this._remoteDataSource);

  final ShowcaseRemoteDataSource _remoteDataSource;

  @override
  Future<List<ProjectShowcaseEntity>> getProjects({String? techFilter, bool? onlySeekingTeammates}) async {
    final models = await _remoteDataSource.getProjects(
      techFilter: techFilter,
      onlySeekingTeammates: onlySeekingTeammates,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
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
  }) async {
    final newModel = ProjectShowcaseModel(
      id: 'proj_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      authorName: authorName,
      authorHandle: authorHandle,
      authorRole: authorRole,
      aiPortfolioScore: aiPortfolioScore,
      title: title,
      description: description,
      techStack: techStack,
      createdAt: DateTime.now().toIso8601String(),
      githubRepoUrl: githubRepoUrl,
      liveDemoUrl: liveDemoUrl,
      lookingForCoFounders: lookingForCoFounders,
      openRoles: openRoles,
    );

    final saved = await _remoteDataSource.saveProject(newModel);
    return saved.toEntity();
  }

  @override
  Future<ProjectShowcaseEntity> toggleUpvote({required String projectId, required bool currentStatus}) async {
    final updated = await _remoteDataSource.toggleUpvote(projectId: projectId, currentStatus: currentStatus);
    return updated.toEntity();
  }

  @override
  Future<List<ProjectShowcaseEntity>> matchmakeWithMyProfile({required String userId}) async {
    final matched = await _remoteDataSource.runAiMatchmaking(userId);
    return matched.map((m) => m.toEntity()).toList();
  }
}
