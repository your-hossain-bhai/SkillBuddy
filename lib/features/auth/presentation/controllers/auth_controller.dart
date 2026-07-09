import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:skillbridge_ai/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:skillbridge_ai/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:skillbridge_ai/features/auth/domain/entities/user_entity.dart';
import 'package:skillbridge_ai/features/auth/domain/repositories/auth_repository.dart';

part 'auth_controller.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  final box = Hive.box<String>('skillbridge_local_cache');
  final remoteDataSource = AuthRemoteDataSourceImpl(box);
  return AuthRepositoryImpl(remoteDataSource);
}

@riverpod
class AuthController extends _$AuthController {
  @override
  FutureOr<UserEntity?> build() async {
    final repository = ref.read(authRepositoryProvider);
    return await repository.getCurrentUser();
  }

  Future<void> signInOrSignUp({
    required String msisdn,
    required String username,
    required String fullName,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    try {
      final user = await repository.signInOrSignUpWithPhone(
        msisdn: msisdn,
        username: username,
        fullName: fullName,
      );
      state = AsyncData(user);
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }

  Future<void> upgradeToPremium(String bdappsSubscriberId) async {
    final current = state.value;
    if (current == null) return;
    final repository = ref.read(authRepositoryProvider);
    await repository.upgradeToPremium(userId: current.id, bdappsSubscriberId: bdappsSubscriberId);
    state = AsyncData(current.copyWith(isPremium: true));
  }

  Future<void> downgradeToFree() async {
    final current = state.value;
    if (current == null) return;
    final repository = ref.read(authRepositoryProvider);
    await repository.downgradeToFree(userId: current.id);
    state = AsyncData(current.copyWith(isPremium: false));
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    final repository = ref.read(authRepositoryProvider);
    await repository.signOut();
    state = const AsyncData(null);
  }
}
