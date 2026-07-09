import 'package:skillbridge_ai/features/auth/domain/entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity?> getCurrentUser();
  Future<UserEntity> signInOrSignUpWithPhone({
    required String msisdn,
    required String username,
    required String fullName,
  });
  Future<void> upgradeToPremium({required String userId, required String bdappsSubscriberId});
  Future<void> downgradeToFree({required String userId});
  Future<void> signOut();
}
