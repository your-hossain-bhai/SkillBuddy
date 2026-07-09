import 'package:skillbridge_ai/features/mentor/data/datasources/mentor_remote_data_source.dart';
import 'package:skillbridge_ai/features/mentor/domain/entities/chat_message_entity.dart';
import 'package:skillbridge_ai/features/mentor/domain/repositories/mentor_repository.dart';

class MentorRepositoryImpl implements MentorRepository {
  MentorRepositoryImpl(this._remoteDataSource);

  final MentorRemoteDataSource _remoteDataSource;

  @override
  Future<List<ChatMessageEntity>> getChatHistory({required String userId}) async {
    final models = await _remoteDataSource.getHistory(userId);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<ChatMessageEntity> sendMessage({
    required String userId,
    required String message,
    String? codeSnippet,
    required MentorMode mode,
  }) async {
    final model = await _remoteDataSource.sendQuery(
      userId: userId,
      message: message,
      codeSnippet: codeSnippet,
      mode: mode.name.toUpperCase(),
    );
    return model.toEntity();
  }

  @override
  Future<void> clearHistory({required String userId}) async {
    await _remoteDataSource.clearAll(userId);
  }
}
