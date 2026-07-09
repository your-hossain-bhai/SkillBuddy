import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:skillbridge_ai/core/network/dio_client.dart';
import 'package:skillbridge_ai/features/mentor/data/datasources/mentor_remote_data_source.dart';
import 'package:skillbridge_ai/features/mentor/data/repositories/mentor_repository_impl.dart';
import 'package:skillbridge_ai/features/mentor/domain/entities/chat_message_entity.dart';
import 'package:skillbridge_ai/features/mentor/domain/repositories/mentor_repository.dart';

part 'mentor_controller.g.dart';

@riverpod
MentorRepository mentorRepository(Ref ref) {
  final dio = ref.watch(dioClientProvider);
  final box = Hive.box<String>('skillbridge_local_cache');
  final dataSource = MentorRemoteDataSourceImpl(dio, box);
  return MentorRepositoryImpl(dataSource);
}

final mentorModeProvider = StateProvider<MentorMode>((ref) => MentorMode.general);
final isAiTypingProvider = StateProvider<bool>((ref) => false);

@riverpod
class MentorController extends _$MentorController {
  @override
  FutureOr<List<ChatMessageEntity>> build() async {
    final repository = ref.read(mentorRepositoryProvider);
    return await repository.getChatHistory(userId: 'usr_dev');
  }

  Future<void> sendUserMessage({
    required String message,
    String? codeSnippet,
  }) async {
    if (message.trim().isEmpty && (codeSnippet == null || codeSnippet.trim().isEmpty)) return;

    final currentList = state.value ?? [];
    final now = DateTime.now();
    final mode = ref.read(mentorModeProvider);

    final optimisticUserMsg = ChatMessageEntity(
      id: 'opt_${now.millisecondsSinceEpoch}',
      sender: MessageSender.user,
      text: message,
      createdAt: now,
      mode: mode,
      codeSnippet: codeSnippet,
    );

    state = AsyncData([...currentList, optimisticUserMsg]);
    ref.read(isAiTypingProvider.notifier).state = true;

    try {
      final repository = ref.read(mentorRepositoryProvider);
      final aiReply = await repository.sendMessage(
        userId: 'usr_dev',
        message: message,
        codeSnippet: codeSnippet,
        mode: mode,
      );

      final updatedHistory = await repository.getChatHistory(userId: 'usr_dev');
      state = AsyncData(updatedHistory);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    } finally {
      ref.read(isAiTypingProvider.notifier).state = false;
    }
  }

  Future<void> clearAllChat() async {
    state = const AsyncLoading();
    final repository = ref.read(mentorRepositoryProvider);
    await repository.clearHistory(userId: 'usr_dev');
    state = const AsyncData([]);
  }
}
