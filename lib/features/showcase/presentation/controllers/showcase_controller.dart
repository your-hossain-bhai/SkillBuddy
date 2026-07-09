import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:skillbridge_ai/features/showcase/data/datasources/showcase_remote_data_source.dart';
import 'package:skillbridge_ai/features/showcase/data/repositories/showcase_repository_impl.dart';
import 'package:skillbridge_ai/features/showcase/domain/entities/project_showcase_entity.dart';
import 'package:skillbridge_ai/features/showcase/domain/repositories/showcase_repository.dart';

part 'showcase_controller.g.dart';

@riverpod
ShowcaseRepository showcaseRepository(Ref ref) {
  final box = Hive.box<String>('skillbridge_local_cache');
  final dataSource = ShowcaseRemoteDataSourceImpl(box);
  return ShowcaseRepositoryImpl(dataSource);
}

final techFilterProvider = StateProvider<String>((ref) => 'All');
final onlySeekingTeammatesProvider = StateProvider<bool>((ref) => false);
final isAiMatchmakingActiveProvider = StateProvider<bool>((ref) => false);

@riverpod
class ShowcaseController extends _$ShowcaseController {
  @override
  FutureOr<List<ProjectShowcaseEntity>> build() async {
    final repository = ref.read(showcaseRepositoryProvider);
    final techFilter = ref.watch(techFilterProvider);
    final onlySeeking = ref.watch(onlySeekingTeammatesProvider);
    final isMatchmaking = ref.watch(isAiMatchmakingActiveProvider);

    if (isMatchmaking) {
      return await repository.matchmakeWithMyProfile(userId: 'usr_dev');
    }
    return await repository.getProjects(techFilter: techFilter, onlySeekingTeammates: onlySeeking);
  }

  Future<void> publishProject({
    required String title,
    required String description,
    required List<String> techStack,
    required String githubRepoUrl,
    String? liveDemoUrl,
    required bool lookingForCoFounders,
    List<String> openRoles = const [],
  }) async {
    final repository = ref.read(showcaseRepositoryProvider);
    final newProject = await repository.createProject(
      userId: 'usr_dev',
      authorName: 'You (Bangladeshi Developer)',
      authorHandle: 'dev_handle',
      authorRole: 'Senior Clean Architect Lead',
      aiPortfolioScore: 95,
      title: title,
      description: description,
      techStack: techStack,
      githubRepoUrl: githubRepoUrl,
      liveDemoUrl: liveDemoUrl,
      lookingForCoFounders: lookingForCoFounders,
      openRoles: openRoles,
    );

    final current = state.value ?? [];
    state = AsyncData([newProject, ...current]);
  }

  Future<void> toggleUpvote(ProjectShowcaseEntity project) async {
    final repository = ref.read(showcaseRepositoryProvider);
    final updated = await repository.toggleUpvote(projectId: project.id, currentStatus: project.isUpvotedByMe);

    final current = state.value ?? [];
    final index = current.indexWhere((p) => p.id == project.id);
    if (index != -1) {
      final newList = List<ProjectShowcaseEntity>.from(current);
      newList[index] = updated;
      state = AsyncData(newList);
    }
  }
}
