import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:skillbridge_ai/features/feed/domain/entities/check_in_post_entity.dart';

part 'check_in_post_model.g.dart';

@JsonSerializable()
class CheckInPostModel {
  CheckInPostModel({
    required this.id,
    required this.userId,
    required this.authorName,
    required this.authorHandle,
    required this.authorStreak,
    required this.title,
    required this.description,
    required this.tag,
    required this.createdAt,
    this.codeSnippet,
    this.githubPrUrl,
    this.upvotesCount = 0,
    this.commentsCount = 0,
    this.isUpvotedByMe = false,
  });

  factory CheckInPostModel.fromJson(Map<String, dynamic> json) =>
      _$CheckInPostModelFromJson(json);

  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'author_name')
  final String authorName;
  @JsonKey(name: 'author_handle')
  final String authorHandle;
  @JsonKey(name: 'author_streak')
  final int authorStreak;
  final String title;
  final String description;
  final String tag;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'code_snippet')
  final String? codeSnippet;
  @JsonKey(name: 'github_pr_url')
  final String? githubPrUrl;
  @JsonKey(name: 'upvotes_count')
  final int upvotesCount;
  @JsonKey(name: 'comments_count')
  final int commentsCount;
  @JsonKey(name: 'is_upvoted_by_me')
  final bool isUpvotedByMe;

  Map<String, dynamic> toJson() => _$CheckInPostModelToJson(this);

  CheckInPostEntity toEntity() => CheckInPostEntity(
        id: id,
        userId: userId,
        authorName: authorName,
        authorHandle: authorHandle,
        authorStreak: authorStreak,
        title: title,
        description: description,
        tag: tag,
        createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
        codeSnippet: codeSnippet,
        githubPrUrl: githubPrUrl,
        upvotesCount: upvotesCount,
        commentsCount: commentsCount,
        isUpvotedByMe: isUpvotedByMe,
      );

  factory CheckInPostModel.fromEntity(CheckInPostEntity entity) => CheckInPostModel(
        id: entity.id,
        userId: entity.userId,
        authorName: entity.authorName,
        authorHandle: entity.authorHandle,
        authorStreak: entity.authorStreak,
        title: entity.title,
        description: entity.description,
        tag: entity.tag,
        createdAt: entity.createdAt.toIso8601String(),
        codeSnippet: entity.codeSnippet,
        githubPrUrl: entity.githubPrUrl,
        upvotesCount: entity.upvotesCount,
        commentsCount: entity.commentsCount,
        isUpvotedByMe: entity.isUpvotedByMe,
      );
}
