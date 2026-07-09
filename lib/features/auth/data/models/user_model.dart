import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:skillbridge_ai/features/auth/domain/entities/user_entity.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  UserModel({
    required this.id,
    required this.username,
    required this.fullName,
    this.avatarUrl,
    this.phoneMsisdn,
    this.isPremium = false,
    this.currentStreak = 0,
    this.totalCheckIns = 0,
    this.portfolioScore = 0,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);

  final String id;
  final String username;
  @JsonKey(name: 'full_name')
  final String fullName;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @JsonKey(name: 'phone_msisdn')
  final String? phoneMsisdn;
  @JsonKey(name: 'is_premium')
  final bool isPremium;
  @JsonKey(name: 'current_streak')
  final int currentStreak;
  @JsonKey(name: 'total_check_ins')
  final int totalCheckIns;
  @JsonKey(name: 'portfolio_score')
  final int portfolioScore;

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserEntity toEntity() => UserEntity(
        id: id,
        username: username,
        fullName: fullName,
        avatarUrl: avatarUrl,
        phoneMsisdn: phoneMsisdn,
        isPremium: isPremium,
        currentStreak: currentStreak,
        totalCheckIns: totalCheckIns,
        portfolioScore: portfolioScore,
      );
}
