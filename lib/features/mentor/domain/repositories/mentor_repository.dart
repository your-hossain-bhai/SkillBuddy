import 'package:skillbridge_ai/features/mentor/domain/entities/chat_message_entity.dart';

abstract class MentorRepository {
  Future<List<ChatMessageEntity>> getChatHistory({required String userId});
  Future<ChatMessageEntity> sendMessage({
    required String userId,
    required String message,
    String? codeSnippet,
    required MentorMode mode,
  });
  Future<void> clearHistory({required String userId});
}
