import 'package:skillbridge_ai/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:skillbridge_ai/features/auth/domain/entities/user_entity.dart';
import 'package:skillbridge_ai/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<UserEntity?> getCurrentUser() async {
    final model = await _remoteDataSource.getCachedOrRemoteUser();
    return model?.toEntity();
  }

  @override
  Future<UserEntity> signInOrSignUpWithPhone({
    required String msisdn,
    required String username,
    required String fullName,
  }) async {
    final model = await _remoteDataSource.saveUser(
      msisdn: msisdn,
      username: username,
      fullName: fullName,
    );
    return model.toEntity();
  }

  @override
  Future<void> upgradeToPremium({required String userId, required String bdappsSubscriberId}) async {
    await _remoteDataSource.updatePremiumStatus(userId: userId, isPremium: true);
  }

  @override
  Future<void> downgradeToFree({required String userId}) async {
    await _remoteDataSource.updatePremiumStatus(userId: userId, isPremium: false);
  }

  @override
  Future<void> signOut() async {
    await _remoteDataSource.clearSession();
  }
}
