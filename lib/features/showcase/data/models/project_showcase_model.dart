import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:skillbridge_ai/features/showcase/domain/entities/project_showcase_entity.dart';

part 'project_showcase_model.g.dart';

@JsonSerializable()
class ProjectShowcaseModel {
  ProjectShowcaseModel({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.authorHandle,
    required this.authorRole,
    required this.aiPortfolioScore,
    required this.title,
    required this.description,
    required this.techStack,
    required this.createdAt,
    required this.githubRepoUrl,
    this.liveDemoUrl,
    this.lookingForCoFounders = false,
    this.openRoles = const [],
    this.upvotesCount = 0,
    this.commentsCount = 0,
    this.isUpvotedByMe = false,
    this.aiMatchReason,
    this.aiMatchPercentage,
  });

  factory ProjectShowcaseModel.fromJson(Map<String, dynamic> json) => _$ProjectShowcaseModelFromJson(json);

  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'author_name')
  final String authorName;
  @JsonKey(name: 'author_handle')
  final String authorHandle;
  @JsonKey(name: 'author_role')
  final String authorRole;
  @JsonKey(name: 'ai_portfolio_score')
  final int aiPortfolioScore;
  final String title;
  final String description;
  @JsonKey(name: 'tech_stack')
  final List<String> techStack;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'github_repo_url')
  final String githubRepoUrl;
  @JsonKey(name: 'live_demo_url')
  final String? liveDemoUrl;
  @JsonKey(name: 'looking_for_co_founders')
  final bool lookingForCoFounders;
  @JsonKey(name: 'open_roles')
  final List<String> openRoles;
  @JsonKey(name: 'upvotes_count')
  final int upvotesCount;
  @JsonKey(name: 'comments_count')
  final int commentsCount;
  @JsonKey(name: 'is_upvoted_by_me')
  final bool isUpvotedByMe;
  @JsonKey(name: 'ai_match_reason')
  final String? aiMatchReason;
  @JsonKey(name: 'ai_match_percentage')
  final int? aiMatchPercentage;

  Map<String, dynamic> toJson() => _$ProjectShowcaseModelToJson(this);

  ProjectShowcaseEntity toEntity() => ProjectShowcaseEntity(
        id: id,
        userId: userId,
        authorName: authorName,
        authorHandle: authorHandle,
        authorRole: authorRole,
        aiPortfolioScore: aiPortfolioScore,
        title: title,
        description: description,
        techStack: techStack,
        createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
        githubRepoUrl: githubRepoUrl,
        liveDemoUrl: liveDemoUrl,
        lookingForCoFounders: lookingForCoFounders,
        openRoles: openRoles,
        upvotesCount: upvotesCount,
        commentsCount: commentsCount,
        isUpvotedByMe: isUpvotedByMe,
        aiMatchReason: aiMatchReason,
        aiMatchPercentage: aiMatchPercentage,
      );

  factory ProjectShowcaseModel.fromEntity(ProjectShowcaseEntity entity) => ProjectShowcaseModel(
        id: entity.id,
        userId: entity.userId,
        authorName: entity.authorName,
        authorHandle: entity.authorHandle,
        authorRole: entity.authorRole,
        aiPortfolioScore: entity.aiPortfolioScore,
        title: entity.title,
        description: entity.description,
        techStack: entity.techStack,
        createdAt: entity.createdAt.toIso8601String(),
        githubRepoUrl: entity.githubRepoUrl,
        liveDemoUrl: entity.liveDemoUrl,
        lookingForCoFounders: entity.lookingForCoFounders,
        openRoles: entity.openRoles,
        upvotesCount: entity.upvotesCount,
        commentsCount: entity.commentsCount,
        isUpvotedByMe: entity.isUpvotedByMe,
        aiMatchReason: entity.aiMatchReason,
        aiMatchPercentage: entity.aiMatchPercentage,
      );
}
