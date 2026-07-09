import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:skillbridge_ai/features/subscription/data/datasources/bdapps_remote_data_source.dart';
import 'package:skillbridge_ai/features/subscription/domain/entities/bdapps_subscription_entity.dart';
import 'package:skillbridge_ai/features/subscription/domain/entities/otp_request_entity.dart';
import 'package:skillbridge_ai/features/subscription/domain/repositories/bdapps_repository.dart';

class BdappsRepositoryImpl implements BdappsRepository {
  BdappsRepositoryImpl(this._remoteDataSource);

  final BdappsRemoteDataSource _remoteDataSource;
  String get _appId => dotenv.env['BDAPPS_APP_ID'] ?? 'APP_999999';

  @override
  Future<OtpRequestEntity> requestOtp({required String msisdn}) async {
    final response = await _remoteDataSource.requestOtp(msisdn);
    return response.toOtpEntity(targetMsisdn: msisdn);
  }

  @override
  Future<BdappsSubscriptionEntity> verifyOtp({
    required String referenceNo,
    required String otp,
  }) async {
    final response = await _remoteDataSource.verifyOtp(referenceNo: referenceNo, otp: otp);
    return response.toSubscriptionEntity(appId: _appId, targetMsisdn: response.subscriberId ?? 'verified_subscriber');
  }

  @override
  Future<BdappsSubscriptionEntity> sendUserSubscription({
    required String msisdn,
    required bool isSubscribe,
  }) async {
    final response = await _remoteDataSource.sendSubscription(msisdn: msisdn, isSubscribe: isSubscribe);
    return response.toSubscriptionEntity(appId: _appId, targetMsisdn: msisdn);
  }

  @override
  Future<BdappsSubscriptionEntity> getSubscriptionStatus({required String msisdn}) async {
    final response = await _remoteDataSource.getSubscriptionStatus(msisdn);
    return response.toSubscriptionEntity(appId: _appId, targetMsisdn: msisdn);
  }
}
