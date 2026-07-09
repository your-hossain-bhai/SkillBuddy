import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:skillbridge_ai/core/errors/app_exceptions.dart';
import 'package:skillbridge_ai/features/showcase/data/models/project_showcase_model.dart';

abstract class ShowcaseRemoteDataSource {
  Future<List<ProjectShowcaseModel>> getProjects({String? techFilter, bool? onlySeekingTeammates});
  Future<ProjectShowcaseModel> saveProject(ProjectShowcaseModel project);
  Future<ProjectShowcaseModel> toggleUpvote({required String projectId, required bool currentStatus});
  Future<List<ProjectShowcaseModel>> runAiMatchmaking(String userId);
}

class ShowcaseRemoteDataSourceImpl implements ShowcaseRemoteDataSource {
  ShowcaseRemoteDataSourceImpl(this._cacheBox);

  final Box<String> _cacheBox;
  static const String _showcaseCacheKey = 'project_showcases_v1';

  @override
  Future<List<ProjectShowcaseModel>> getProjects({String? techFilter, bool? onlySeekingTeammates}) async {
    try {
      final cachedJson = _cacheBox.get(_showcaseCacheKey);
      List<ProjectShowcaseModel> projects;

      if (cachedJson == null || cachedJson.isEmpty) {
        projects = _getPreSeededProjects();
        await _saveListToCache(projects);
      } else {
        final List<dynamic> rawList = jsonDecode(cachedJson) as List<dynamic>;
        projects = rawList.map((e) => ProjectShowcaseModel.fromJson(e as Map<String, dynamic>)).toList();
      }

      var filtered = projects;
      if (techFilter != null && techFilter != 'All' && techFilter.isNotEmpty) {
        filtered = filtered.where((p) => p.techStack.any((t) => t.toLowerCase() == techFilter.toLowerCase())).toList();
      }
      if (onlySeekingTeammates == true) {
        filtered = filtered.where((p) => p.lookingForCoFounders).toList();
      }
      return filtered;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to hydrate project showcase feed: $e');
    }
  }

  @override
  Future<ProjectShowcaseModel> saveProject(ProjectShowcaseModel project) async {
    try {
      final current = await getProjects();
      final updated = [project, ...current];
      await _saveListToCache(updated);
      return project;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to persist published project: $e');
    }
  }

  @override
  Future<ProjectShowcaseModel> toggleUpvote({required String projectId, required bool currentStatus}) async {
    try {
      final current = await getProjects();
      final index = current.indexWhere((p) => p.id == projectId);
      if (index == -1) throw const AppException.unknown(message: 'Project showcase not found.');

      final target = current[index];
      final newStatus = !currentStatus;
      final newCount = newStatus ? target.upvotesCount + 1 : (target.upvotesCount > 0 ? target.upvotesCount - 1 : 0);

      final updatedModel = ProjectShowcaseModel(
        id: target.id,
        userId: target.userId,
        authorName: target.authorName,
        authorHandle: target.authorHandle,
        authorRole: target.authorRole,
        aiPortfolioScore: target.aiPortfolioScore,
        title: target.title,
        description: target.description,
        techStack: target.techStack,
        createdAt: target.createdAt,
        githubRepoUrl: target.githubRepoUrl,
        liveDemoUrl: target.liveDemoUrl,
        lookingForCoFounders: target.lookingForCoFounders,
        openRoles: target.openRoles,
        upvotesCount: newCount,
        commentsCount: target.commentsCount,
        isUpvotedByMe: newStatus,
        aiMatchReason: target.aiMatchReason,
        aiMatchPercentage: target.aiMatchPercentage,
      );

      current[index] = updatedModel;
      await _saveListToCache(current);
      return updatedModel;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to toggle showcase upvote: $e');
    }
  }

  @override
  Future<List<ProjectShowcaseModel>> runAiMatchmaking(String userId) async {
    try {
      final current = await getProjects(onlySeekingTeammates: true);
      // Simulate high-speed cosine similarity match against user profile vector
      final matched = current.map((p) {
        if (p.id == 'proj_001') {
          return ProjectShowcaseModel(
            id: p.id,
            userId: p.userId,
            authorName: p.authorName,
            authorHandle: p.authorHandle,
            authorRole: p.authorRole,
            aiPortfolioScore: p.aiPortfolioScore,
            title: p.title,
            description: p.description,
            techStack: p.techStack,
            createdAt: p.createdAt,
            githubRepoUrl: p.githubRepoUrl,
            liveDemoUrl: p.liveDemoUrl,
            lookingForCoFounders: p.lookingForCoFounders,
            openRoles: p.openRoles,
            upvotesCount: p.upvotesCount,
            commentsCount: p.commentsCount,
            isUpvotedByMe: p.isUpvotedByMe,
            aiMatchPercentage: 96,
            aiMatchReason:
                '✨ 96% AI Cosine Match: Your verified 18-day Flutter clean architecture check-in streak and bdapps OTP mastery perfectly fulfill their open Mobile & Carrier Lead role!',
          );
        } else {
          return ProjectShowcaseModel(
            id: p.id,
            userId: p.userId,
            authorName: p.authorName,
            authorHandle: p.authorHandle,
            authorRole: p.authorRole,
            aiPortfolioScore: p.aiPortfolioScore,
            title: p.title,
            description: p.description,
            techStack: p.techStack,
            createdAt: p.createdAt,
            githubRepoUrl: p.githubRepoUrl,
            liveDemoUrl: p.liveDemoUrl,
            lookingForCoFounders: p.lookingForCoFounders,
            openRoles: p.openRoles,
            upvotesCount: p.upvotesCount,
            commentsCount: p.commentsCount,
            isUpvotedByMe: p.isUpvotedByMe,
            aiMatchPercentage: 88,
            aiMatchReason:
                '✨ 88% AI Cosine Match: Your PostgreSQL vector database coursework aligns with their need for an RAG & Embedding Specialist!',
          );
        }
      }).toList();

      matched.sort((a, b) => (b.aiMatchPercentage ?? 0).compareTo(a.aiMatchPercentage ?? 0));
      return matched;
    } catch (e) {
      throw AppException.unknown(message: 'AI Matchmaking failed: $e');
    }
  }

  Future<void> _saveListToCache(List<ProjectShowcaseModel> list) async {
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await _cacheBox.put(_showcaseCacheKey, encoded);
  }

  List<ProjectShowcaseModel> _getPreSeededProjects() {
    final now = DateTime.now();
    return [
      ProjectShowcaseModel(
        id: 'proj_001',
        userId: 'usr_fahim',
        authorName: 'Fahim Rahman & Team',
        authorHandle: 'fahim_dev',
        authorRole: 'Founder & Principal Mobile Architect',
        aiPortfolioScore: 98,
        title: 'SkillBridge AI — Carrier-Verified Engineering Ecosystem',
        description:
            'A production-ready SaaS mobile application combining bdapps carrier billing (BDT 5/Day), verifiable daily check-in streaks, Gemini 2.5 Pro adaptive roadmaps, and 24/7 RAG mentorship.',
        techStack: ['#Flutter', '#bdapps', '#CleanArchitecture', '#Riverpod', '#Supabase', '#pgvector'],
        createdAt: now.subtract(const Duration(hours: 4)).toIso8601String(),
        githubRepoUrl: 'https://github.com/skillbridge-ai/mobile-app',
        liveDemoUrl: 'https://skillbridge.ai/demo',
        lookingForCoFounders: true,
        openRoles: ['Senior Mobile & Carrier Billing Lead', 'AI & RAG Edge Engineer', 'Growth Lead (BD Market)'],
        upvotesCount: 84,
        commentsCount: 18,
        isUpvotedByMe: true,
        aiMatchPercentage: 96,
        aiMatchReason:
            '✨ 96% AI Cosine Match: Your verified 18-day Flutter clean architecture check-in streak and bdapps OTP mastery perfectly fulfill their open Mobile & Carrier Lead role!',
      ),
      ProjectShowcaseModel(
        id: 'proj_002',
        userId: 'usr_nafisa',
        authorName: 'Nafisa Kamal',
        authorHandle: 'nafisa_ai',
        authorRole: 'Lead AI Engineer',
        aiPortfolioScore: 94,
        title: 'FinTech Telco Micro-Billing Gateway & Fraud Guard',
        description:
            'Low-latency API middleware handling telco subscriber tokens, automated retry mechanisms, and anomaly detection for digital goods across South Asia.',
        techStack: ['#Backend', '#bdapps', '#Supabase', '#AI'],
        createdAt: now.subtract(const Duration(hours: 12)).toIso8601String(),
        githubRepoUrl: 'https://github.com/nafisa-ai/telco-billing-guard',
        liveDemoUrl: 'https://telcoguard.io',
        lookingForCoFounders: true,
        openRoles: ['RAG & Embedding Specialist', 'Security Compliance Engineer'],
        upvotesCount: 52,
        commentsCount: 9,
        isUpvotedByMe: false,
        aiMatchPercentage: 88,
        aiMatchReason:
            '✨ 88% AI Cosine Match: Your PostgreSQL vector database coursework aligns with their need for an RAG & Embedding Specialist!',
      ),
      ProjectShowcaseModel(
        id: 'proj_003',
        userId: 'usr_sadman',
        authorName: 'Sadman Sakib',
        authorHandle: 'sadman_sys',
        authorRole: 'Full-Stack Systems Architect',
        aiPortfolioScore: 89,
        title: 'High-Performance Legal Document Analyzer (pgvector RAG)',
        description:
            'Open-source Supabase Edge Function pipeline parsing 500-page contracts using 1536-dimensional vector similarity indexing and structured Gemini 2.5 Pro extraction.',
        techStack: ['#AI', '#Backend', '#pgvector', '#TypeScript'],
        createdAt: now.subtract(const Duration(days: 1)).toIso8601String(),
        githubRepoUrl: 'https://github.com/sadman-sys/legal-rag-engine',
        lookingForCoFounders: false,
        openRoles: [],
        upvotesCount: 41,
        commentsCount: 5,
        isUpvotedByMe: false,
      ),
    ];
  }
}
