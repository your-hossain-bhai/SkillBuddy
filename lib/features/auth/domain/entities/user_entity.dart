import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_entity.freezed.dart';

@freezed
class UserEntity with _$UserEntity {
  const factory UserEntity({
    required String id,
    required String username,
    required String fullName,
    String? avatarUrl,
    String? phoneMsisdn,
    @Default(false) bool isPremium,
    @Default(0) int currentStreak,
    @Default(0) int totalCheckIns,
    @Default(0) int portfolioScore,
  }) = _UserEntity;
}
