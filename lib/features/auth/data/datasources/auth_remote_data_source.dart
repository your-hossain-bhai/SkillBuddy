import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:skillbridge_ai/core/errors/app_exceptions.dart';
import 'package:skillbridge_ai/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel?> getCachedOrRemoteUser();
  Future<UserModel> saveUser({required String msisdn, required String username, required String fullName});
  Future<void> updatePremiumStatus({required String userId, required bool isPremium});
  Future<void> clearSession();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._cacheBox);

  final Box<String> _cacheBox;
  static const String _userCacheKey = 'current_user_profile';

  @override
  Future<UserModel?> getCachedOrRemoteUser() async {
    try {
      final cachedJson = _cacheBox.get(_userCacheKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final data = jsonDecode(cachedJson) as Map<String, dynamic>;
        return UserModel.fromJson(data);
      }
      return null;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to retrieve local session profile: $e');
    }
  }

  @override
  Future<UserModel> saveUser({required String msisdn, required String username, required String fullName}) async {
    try {
      final userModel = UserModel(
        id: 'usr_${msisdn.replaceAll(RegExp(r'[^0-9]'), '')}',
        username: username.isEmpty ? 'developer_${msisdn.substring(msisdn.length - 4)}' : username,
        fullName: fullName.isEmpty ? 'Bangladeshi Developer' : fullName,
        phoneMsisdn: msisdn,
        isPremium: false,
        currentStreak: 1,
        totalCheckIns: 1,
        portfolioScore: 65,
      );

      await _cacheBox.put(_userCacheKey, jsonEncode(userModel.toJson()));
      return userModel;
    } catch (e) {
      throw AppException.unknown(message: 'Failed to save session profile: $e');
    }
  }

  @override
  Future<void> updatePremiumStatus({required String userId, required bool isPremium}) async {
    try {
      final cachedJson = _cacheBox.get(_userCacheKey);
      if (cachedJson != null) {
        final data = jsonDecode(cachedJson) as Map<String, dynamic>;
        data['is_premium'] = isPremium;
        await _cacheBox.put(_userCacheKey, jsonEncode(data));
      }
    } catch (e) {
      throw AppException.unknown(message: 'Failed to update premium subscription state: $e');
    }
  }

  @override
  Future<void> clearSession() async {
    await _cacheBox.delete(_userCacheKey);
  }
}
