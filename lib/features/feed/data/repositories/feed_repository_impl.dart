import 'package:skillbridge_ai/features/feed/data/datasources/feed_remote_data_source.dart';
import 'package:skillbridge_ai/features/feed/data/models/check_in_post_model.dart';
import 'package:skillbridge_ai/features/feed/domain/entities/check_in_post_entity.dart';
import 'package:skillbridge_ai/features/feed/domain/repositories/feed_repository.dart';

class FeedRepositoryImpl implements FeedRepository {
  FeedRepositoryImpl(this._remoteDataSource);

  final FeedRemoteDataSource _remoteDataSource;

  @override
  Future<List<CheckInPostEntity>> getPublicFeed({String? tagFilter}) async {
    final models = await _remoteDataSource.getFeed(tagFilter: tagFilter);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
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
  }) async {
    final newModel = CheckInPostModel(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      authorName: authorName,
      authorHandle: authorHandle,
      authorStreak: authorStreak,
      title: title,
      description: description,
      tag: tag,
      createdAt: DateTime.now().toIso8601String(),
      codeSnippet: codeSnippet?.isNotEmpty == true ? codeSnippet : null,
      githubPrUrl: githubPrUrl?.isNotEmpty == true ? githubPrUrl : null,
    );

    final saved = await _remoteDataSource.saveCheckIn(newModel);
    return saved.toEntity();
  }

  @override
  Future<CheckInPostEntity> toggleUpvote({required String postId, required bool currentStatus}) async {
    final updated = await _remoteDataSource.toggleUpvote(postId: postId, currentStatus: currentStatus);
    return updated.toEntity();
  }
}
