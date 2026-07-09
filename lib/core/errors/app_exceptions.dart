import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_exceptions.freezed.dart';

/// Sealed exception hierarchy for SkillBridge AI.
@freezed
class AppException with _$AppException implements Exception {
  const factory AppException.network({
    required String message,
    int? statusCode,
  }) = _NetworkException;

  const factory AppException.bdapps({
    required String statusCode,
    required String statusDetail,
  }) = _BdappsException;

  const factory AppException.supabase({
    required String message,
    String? code,
  }) = _SupabaseException;

  const factory AppException.unauthorized({
    @Default('Please sign in or complete OTP verification to continue.')
    String message,
  }) = _UnauthorizedException;

  const factory AppException.unknown({
    @Default('An unexpected error occurred. Please try again.') String message,
  }) = _UnknownException;
}
