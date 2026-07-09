import 'package:freezed_annotation/freezed_annotation.dart';

part 'otp_request_entity.freezed.dart';

@freezed
class OtpRequestEntity with _$OtpRequestEntity {
  const factory OtpRequestEntity({
    required String referenceNo,
    required String statusCode,
    required String statusDetail,
    required String subscriberId,
  }) = _OtpRequestEntity;
}
