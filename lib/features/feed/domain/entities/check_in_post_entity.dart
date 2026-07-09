import 'package:freezed_annotation/freezed_annotation.dart';

part 'check_in_post_entity.freezed.dart';

@freezed
class CheckInPostEntity with _$CheckInPostEntity {
  const factory CheckInPostEntity({
    required String id,
    required String userId,
    required String authorName,
    required String authorHandle,
    required int authorStreak,
    required String title,
    required String description,
    required String tag,
    required DateTime createdAt,
    String? codeSnippet,
    String? githubPrUrl,
    @Default(0) int upvotesCount,
    @Default(0) int commentsCount,
    @Default(false) bool isUpvotedByMe,
  }) = _CheckInPostEntity;
}
