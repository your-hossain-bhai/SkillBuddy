import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_message_entity.freezed.dart';

enum MessageSender { user, ai }
enum MentorMode { general, codeReview, debug, architecture }

@freezed
class ChatMessageEntity with _$ChatMessageEntity {
  const factory ChatMessageEntity({
    required String id,
    required MessageSender sender,
    required String text,
    required DateTime createdAt,
    @Default(MentorMode.general) MentorMode mode,
    String? codeSnippet,
    @Default(false) bool isStreaming,
  }) = _ChatMessageEntity;
}
