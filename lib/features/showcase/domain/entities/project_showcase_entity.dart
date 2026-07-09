import 'package:freezed_annotation/freezed_annotation.dart';

part 'project_showcase_entity.freezed.dart';

@freezed
class ProjectShowcaseEntity with _$ProjectShowcaseEntity {
  const factory ProjectShowcaseEntity({
    required String id,
    required String userId,
    required String authorName,
    required String authorHandle,
    required String authorRole,
    required int aiPortfolioScore,
    required String title,
    required String description,
    required List<String> techStack,
    required DateTime createdAt,
    required String githubRepoUrl,
    String? liveDemoUrl,
    @Default(false) bool lookingForCoFounders,
    @Default([]) List<String> openRoles,
    @Default(0) int upvotesCount,
    @Default(0) int commentsCount,
    @Default(false) bool isUpvotedByMe,
    String? aiMatchReason,
    int? aiMatchPercentage,
  }) = _ProjectShowcaseEntity;
}
