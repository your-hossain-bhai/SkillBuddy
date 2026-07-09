import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:skillbridge_ai/features/mentor/domain/entities/chat_message_entity.dart';

part 'chat_message_model.g.dart';

@JsonSerializable()
class ChatMessageModel {
  ChatMessageModel({
    required this.id,
    required this.sender,
    required this.text,
    required this.createdAt,
    this.mode = 'GENERAL',
    this.codeSnippet,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) => _$ChatMessageModelFromJson(json);

  final String id;
  final String sender; // 'USER' | 'AI'
  final String text;
  @JsonKey(name: 'created_at')
  final String createdAt;
  final String mode;
  @JsonKey(name: 'code_snippet')
  final String? codeSnippet;

  Map<String, dynamic> toJson() => _$ChatMessageModelToJson(this);

  MessageSender toSenderEnum() => sender.toUpperCase() == 'AI' ? MessageSender.ai : MessageSender.user;

  MentorMode toModeEnum() {
    switch (mode.toUpperCase()) {
      case 'CODEREVIEW':
      case 'CODE_REVIEW':
        return MentorMode.codeReview;
      case 'DEBUG':
        return MentorMode.debug;
      case 'ARCHITECTURE':
        return MentorMode.architecture;
      default:
        return MentorMode.general;
    }
  }

  ChatMessageEntity toEntity() => ChatMessageEntity(
        id: id,
        sender: toSenderEnum(),
        text: text,
        createdAt: DateTime.tryParse(createdAt) ?? DateTime.now(),
        mode: toModeEnum(),
        codeSnippet: codeSnippet,
      );

  factory ChatMessageModel.fromEntity(ChatMessageEntity entity) => ChatMessageModel(
        id: entity.id,
        sender: entity.sender == MessageSender.ai ? 'AI' : 'USER',
        text: entity.text,
        createdAt: entity.createdAt.toIso8601String(),
        mode: entity.mode.name.toUpperCase(),
        codeSnippet: entity.codeSnippet,
      );
}
