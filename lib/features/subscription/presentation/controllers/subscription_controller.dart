import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:skillbridge_ai/core/network/dio_client.dart';
import 'package:skillbridge_ai/features/subscription/data/datasources/bdapps_remote_data_source.dart';
import 'package:skillbridge_ai/features/subscription/data/repositories/bdapps_repository_impl.dart';
import 'package:skillbridge_ai/features/subscription/domain/entities/bdapps_subscription_entity.dart';
import 'package:skillbridge_ai/features/subscription/domain/entities/otp_request_entity.dart';
import 'package:skillbridge_ai/features/subscription/domain/repositories/bdapps_repository.dart';

part 'subscription_controller.g.dart';

@riverpod
BdappsRepository bdappsRepository(Ref ref) {
  final dio = ref.watch(dioClientProvider);
  final remoteDataSource = BdappsRemoteDataSourceImpl(dio);
  return BdappsRepositoryImpl(remoteDataSource);
}

@riverpod
class SubscriptionController extends _$SubscriptionController {
  @override
  FutureOr<BdappsSubscriptionEntity?> build() async {
    // Initial state is null or checked on startup if msisdn is stored in secure cache
    return null;
  }

  /// Initiates OTP request flow for the Bangladeshi mobile number (`tel:88018...`).
  Future<OtpRequestEntity> requestOtp(String msisdn) async {
    state = const AsyncLoading();
    final repository = ref.read(bdappsRepositoryProvider);
    try {
      final formattedMsisdn = msisdn.startsWith('tel:') ? msisdn : 'tel:$msisdn';
      final otpResult = await repository.requestOtp(msisdn: formattedMsisdn);
      state = const AsyncData(null); // Keep active sub state, wait for verification
      return otpResult;
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }

  /// Verifies the 6-digit OTP code entered by the user.
  Future<BdappsSubscriptionEntity> verifyOtp({
    required String referenceNo,
    required String otp,
  }) async {
    state = const AsyncLoading();
    final repository = ref.read(bdappsRepositoryProvider);
    try {
      final subEntity = await repository.verifyOtp(referenceNo: referenceNo, otp: otp);
      state = AsyncData(subEntity);
      return subEntity;
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }

  /// Mandatory bdapps compliance: Cancels subscription (`action: 0`).
  Future<BdappsSubscriptionEntity> cancelSubscription(String msisdn) async {
    state = const AsyncLoading();
    final repository = ref.read(bdappsRepositoryProvider);
    try {
      final formattedMsisdn = msisdn.startsWith('tel:') ? msisdn : 'tel:$msisdn';
      final subEntity = await repository.sendUserSubscription(
        msisdn: formattedMsisdn,
        isSubscribe: false,
      );
      state = AsyncData(subEntity);
      return subEntity;
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }

  /// Checks subscription status directly (`/subscription/getStatus`).
  Future<void> checkSubscriptionStatus(String msisdn) async {
    state = const AsyncLoading();
    final repository = ref.read(bdappsRepositoryProvider);
    try {
      final formattedMsisdn = msisdn.startsWith('tel:') ? msisdn : 'tel:$msisdn';
      final subEntity = await repository.getSubscriptionStatus(msisdn: formattedMsisdn);
      state = AsyncData(subEntity);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}
