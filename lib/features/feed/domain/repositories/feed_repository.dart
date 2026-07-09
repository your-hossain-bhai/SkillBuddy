import 'package:skillbridge_ai/features/feed/domain/entities/check_in_post_entity.dart';

abstract class FeedRepository {
  Future<List<CheckInPostEntity>> getPublicFeed({String? tagFilter});
  Future<CheckInPostEntity> createCheckIn({
    required String userId,
    required String authorName,
    required String authorHandle,
    required int authorStreak,
    required String title,
    required String description,
    required String tag,
    String? codeSnippet,
    String? githubPrUrl,
  });
  Future<CheckInPostEntity> toggleUpvote({required String postId, required bool currentStatus});
}
