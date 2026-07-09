import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:skillbridge_ai/features/feed/data/datasources/feed_remote_data_source.dart';
import 'package:skillbridge_ai/features/feed/data/repositories/feed_repository_impl.dart';
import 'package:skillbridge_ai/features/feed/domain/entities/check_in_post_entity.dart';
import 'package:skillbridge_ai/features/feed/domain/repositories/feed_repository.dart';

part 'feed_controller.g.dart';

@riverpod
FeedRepository feedRepository(Ref ref) {
  final box = Hive.box<String>('skillbridge_local_cache');
  final dataSource = FeedRemoteDataSourceImpl(box);
  return FeedRepositoryImpl(dataSource);
}

@riverpod
class FeedController extends _$FeedController {
  String _currentTagFilter = 'All';

  @override
  FutureOr<List<CheckInPostEntity>> build() async {
    final repository = ref.read(feedRepositoryProvider);
    return await repository.getPublicFeed(tagFilter: _currentTagFilter);
  }

  Future<void> setTagFilter(String tag) async {
    _currentTagFilter = tag;
    state = const AsyncLoading();
    final repository = ref.read(feedRepositoryProvider);
    state = AsyncData(await repository.getPublicFeed(tagFilter: _currentTagFilter));
  }

  Future<void> submitCheckIn({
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
    final repository = ref.read(feedRepositoryProvider);
    final newPost = await repository.createCheckIn(
      userId: userId,
      authorName: authorName,
      authorHandle: authorHandle,
      authorStreak: authorStreak,
      title: title,
      description: description,
      tag: tag,
      codeSnippet: codeSnippet,
      githubPrUrl: githubPrUrl,
    );

    final current = state.value ?? [];
    state = AsyncData([newPost, ...current]);
  }

  Future<void> toggleUpvote(CheckInPostEntity post) async {
    final repository = ref.read(feedRepositoryProvider);
    final updated = await repository.toggleUpvote(postId: post.id, currentStatus: post.isUpvotedByMe);

    final current = state.value ?? [];
    final index = current.indexWhere((p) => p.id == post.id);
    if (index != -1) {
      final newList = List<CheckInPostEntity>.from(current);
      newList[index] = updated;
      state = AsyncData(newList);
    }
  }
}
