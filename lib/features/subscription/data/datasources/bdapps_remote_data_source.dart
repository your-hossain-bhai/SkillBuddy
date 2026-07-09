import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:skillbridge_ai/core/errors/app_exceptions.dart';
import 'package:skillbridge_ai/features/subscription/data/models/bdapps_response_model.dart';

abstract class BdappsRemoteDataSource {
  Future<BdappsResponseModel> requestOtp(String msisdn);
  Future<BdappsResponseModel> verifyOtp({required String referenceNo, required String otp});
  Future<BdappsResponseModel> sendSubscription({required String msisdn, required bool isSubscribe});
  Future<BdappsResponseModel> getSubscriptionStatus(String msisdn);
}

class BdappsRemoteDataSourceImpl implements BdappsRemoteDataSource {
  BdappsRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  String get _appId => dotenv.env['BDAPPS_APP_ID'] ?? 'APP_999999';
  String get _password => dotenv.env['BDAPPS_APP_PASSWORD'] ?? 'password_placeholder';

  @override
  Future<BdappsResponseModel> requestOtp(String msisdn) async {
    try {
      final response = await _dio.post(
        '/otp/request',
        data: {
          'version': '1.0',
          'applicationId': _appId,
          'password': _password,
          'subscriberId': msisdn,
          'applicationHash': 'SkillBridgeAI_Dev',
        },
      );
      return _parseOrThrow(response.data);
    } on DioException {
      rethrow;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to process OTP request payload: $e');
    }
  }

  @override
  Future<BdappsResponseModel> verifyOtp({required String referenceNo, required String otp}) async {
    try {
      final response = await _dio.post(
        '/otp/verify',
        data: {
          'version': '1.0',
          'applicationId': _appId,
          'password': _password,
          'referenceNo': referenceNo,
          'otp': otp,
        },
      );
      return _parseOrThrow(response.data);
    } on DioException {
      rethrow;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to process OTP verification: $e');
    }
  }

  @override
  Future<BdappsResponseModel> sendSubscription({required String msisdn, required bool isSubscribe}) async {
    try {
      final response = await _dio.post(
        '/subscription/send',
        data: {
          'version': '1.0',
          'applicationId': _appId,
          'password': _password,
          'subscriberId': msisdn,
          'action': isSubscribe ? '1' : '0', // 1: Subscribe, 0: Unsubscribe
        },
      );
      return _parseOrThrow(response.data);
    } on DioException {
      rethrow;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to process subscription action: $e');
    }
  }

  @override
  Future<BdappsResponseModel> getSubscriptionStatus(String msisdn) async {
    try {
      final response = await _dio.post(
        '/subscription/getStatus',
        data: {
          'version': '1.0',
          'applicationId': _appId,
          'password': _password,
          'subscriberId': msisdn,
        },
      );
      return _parseOrThrow(response.data);
    } on DioException {
      rethrow;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to check subscriber status: $e');
    }
  }

  BdappsResponseModel _parseOrThrow(dynamic data) {
    if (data is Map<String, dynamic>) {
      final model = BdappsResponseModel.fromJson(data);
      // S1000 is the standard bdapps success status code
      if (model.statusCode != 'S1000') {
        throw AppException.bdapps(
          statusCode: model.statusCode,
          statusDetail: model.statusDetail,
        );
      }
      return model;
    }
    throw const AppException.unknown(message: 'Invalid JSON format received from bdapps API gateway.');
  }
}
