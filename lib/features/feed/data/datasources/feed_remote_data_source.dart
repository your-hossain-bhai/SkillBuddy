import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:skillbridge_ai/core/errors/app_exceptions.dart';
import 'package:skillbridge_ai/features/feed/data/models/check_in_post_model.dart';

abstract class FeedRemoteDataSource {
  Future<List<CheckInPostModel>> getFeed({String? tagFilter});
  Future<CheckInPostModel> saveCheckIn(CheckInPostModel post);
  Future<CheckInPostModel> toggleUpvote({required String postId, required bool currentStatus});
}

class FeedRemoteDataSourceImpl implements FeedRemoteDataSource {
  FeedRemoteDataSourceImpl(this._cacheBox);

  final Box<String> _cacheBox;
  static const String _feedCacheKey = 'public_feed_posts_v1';

  @override
  Future<List<CheckInPostModel>> getFeed({String? tagFilter}) async {
    try {
      final cachedJson = _cacheBox.get(_feedCacheKey);
      List<CheckInPostModel> posts;

      if (cachedJson == null || cachedJson.isEmpty) {
        posts = _getPreSeededPosts();
        await _saveListToCache(posts);
      } else {
        final List<dynamic> rawList = jsonDecode(cachedJson) as List<dynamic>;
        posts = rawList.map((e) => CheckInPostModel.fromJson(e as Map<String, dynamic>)).toList();
      }

      if (tagFilter != null && tagFilter != 'All' && tagFilter.isNotEmpty) {
        return posts.where((p) => p.tag.toLowerCase() == tagFilter.toLowerCase()).toList();
      }
      return posts;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to hydrate public check-in feed: $e');
    }
  }

  @override
  Future<CheckInPostModel> saveCheckIn(CheckInPostModel post) async {
    try {
      final currentList = await getFeed();
      final updatedList = [post, ...currentList];
      await _saveListToCache(updatedList);
      return post;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to persist check-in post: $e');
    }
  }

  @override
  Future<CheckInPostModel> toggleUpvote({required String postId, required bool currentStatus}) async {
    try {
      final currentList = await getFeed();
      final index = currentList.indexWhere((p) => p.id == postId);
      if (index == -1) {
        throw const AppException.unknown(message: 'Post not found in active feed.');
      }
      final target = currentList[index];
      final newStatus = !currentStatus;
      final newCount = newStatus ? target.upvotesCount + 1 : (target.upvotesCount > 0 ? target.upvotesCount - 1 : 0);

      final updatedPost = CheckInPostModel(
        id: target.id,
        userId: target.userId,
        authorName: target.authorName,
        authorHandle: target.authorHandle,
        authorStreak: target.authorStreak,
        title: target.title,
        description: target.description,
        tag: target.tag,
        createdAt: target.createdAt,
        codeSnippet: target.codeSnippet,
        githubPrUrl: target.githubPrUrl,
        upvotesCount: newCount,
        commentsCount: target.commentsCount,
        isUpvotedByMe: newStatus,
      );

      currentList[index] = updatedPost;
      await _saveListToCache(currentList);
      return updatedPost;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to toggle upvote: $e');
    }
  }

  Future<void> _saveListToCache(List<CheckInPostModel> list) async {
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await _cacheBox.put(_feedCacheKey, encoded);
  }

  List<CheckInPostModel> _getPreSeededPosts() {
    final now = DateTime.now();
    return [
      CheckInPostModel(
        id: 'post_001',
        userId: 'usr_fahim',
        authorName: 'Fahim Rahman',
        authorHandle: 'fahim_dev',
        authorStreak: 18,
        title: 'Implemented bdapps Telco Carrier Billing Engine & OTP Guard',
        description:
            'Integrated the official developer.bdapps.com /otp/request and /otp/verify endpoints using Dio interceptors and Riverpod state management. Added full 1-click unsubscription compliance inside profile settings.',
        tag: '#Flutter',
        createdAt: now.subtract(const Duration(minutes: 42)).toIso8601String(),
        codeSnippet:
            'final response = await _dio.post(\'/otp/verify\',\n  data: {\n    \'version\': \'1.0\',\n    \'applicationId\': _appId,\n    \'password\': _password,\n    \'referenceNo\': refNo,\n    \'otp\': otpCode,\n  },\n);',
        githubPrUrl: 'https://github.com/skillbridge-ai/mobile-app/pull/14',
        upvotesCount: 34,
        commentsCount: 6,
        isUpvotedByMe: true,
      ),
      CheckInPostModel(
        id: 'post_002',
        userId: 'usr_nafisa',
        authorName: 'Nafisa Kamal',
        authorHandle: 'nafisa_ai',
        authorStreak: 25,
        title: 'Engineered Adaptive Roadmap Graph with Gemini 2.5 Pro',
        description:
            'Configured Supabase Edge Functions to prompt Google Gemini 2.5 Pro for dynamic dependency DAG generation based on user target roles (e.g. Senior Backend Engineer vs ML Specialist).',
        tag: '#AI',
        createdAt: now.subtract(const Duration(hours: 3)).toIso8601String(),
        codeSnippet:
            'const prompt = `Analyze developer skills and output JSON DAG milestones with explicit prerequisites.`;\nconst result = await geminiModel.generateContent(prompt);',
        githubPrUrl: 'https://github.com/skillbridge-ai/edge-functions/pull/8',
        upvotesCount: 48,
        commentsCount: 11,
        isUpvotedByMe: false,
      ),
      CheckInPostModel(
        id: 'post_003',
        userId: 'usr_sadman',
        authorName: 'Sadman Sakib',
        authorHandle: 'sadman_sys',
        authorStreak: 12,
        title: 'High-Performance Row Level Security (RLS) & Vector Indexing',
        description:
            'Configured PostgreSQL pgvector and GIN indexes in Supabase for sub-millisecond AI teammate matchmaking across 10,000 developer portfolios.',
        tag: '#Backend',
        createdAt: now.subtract(const Duration(hours: 7)).toIso8601String(),
        codeSnippet:
            'CREATE POLICY "Public profiles are readable by everyone"\n  ON public.profiles FOR SELECT USING (true);\nCREATE INDEX idx_profiles_skills_vector ON public.profiles USING ivfflat (skills_embedding vector_cosine_ops);',
        githubPrUrl: 'https://github.com/skillbridge-ai/backend-migrations/pull/3',
        upvotesCount: 29,
        commentsCount: 4,
        isUpvotedByMe: false,
      ),
    ];
  }
}
