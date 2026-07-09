import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:skillbridge_ai/features/subscription/domain/entities/bdapps_subscription_entity.dart';
import 'package:skillbridge_ai/features/subscription/domain/entities/otp_request_entity.dart';

part 'bdapps_response_model.g.dart';

@JsonSerializable()
class BdappsResponseModel {
  BdappsResponseModel({
    required this.statusCode,
    required this.statusDetail,
    this.version = '1.0',
    this.referenceNo,
    this.subscriptionStatus,
    this.subscriberId,
    this.frequency,
  });

  factory BdappsResponseModel.fromJson(Map<String, dynamic> json) =>
      _$BdappsResponseModelFromJson(json);

  final String statusCode;
  final String statusDetail;
  final String? version;
  final String? referenceNo;
  final String? subscriptionStatus;
  final String? subscriberId;
  final String? frequency;

  Map<String, dynamic> toJson() => _$BdappsResponseModelToJson(this);

  /// Helper converting Swagger status code ('REGISTERED', 'UNREGISTERED') to internal Enum.
  BdappsSubscriptionStatus toStatusEnum() {
    final status = subscriptionStatus?.toUpperCase() ?? '';
    if (status.contains('REGISTERED') && !status.contains('UN')) {
      return BdappsSubscriptionStatus.active;
    } else if (status.contains('UNREGISTERED') || status.contains('CANCEL')) {
      return BdappsSubscriptionStatus.cancelled;
    } else if (status.contains('PENDING')) {
      return BdappsSubscriptionStatus.pendingOtp;
    }
    return BdappsSubscriptionStatus.unregistered;
  }

  /// Converts DTO to pure domain `BdappsSubscriptionEntity`.
  BdappsSubscriptionEntity toSubscriptionEntity({required String appId, required String targetMsisdn}) {
    return BdappsSubscriptionEntity(
      subscriberId: subscriberId ?? targetMsisdn,
      applicationId: appId,
      status: toStatusEnum(),
      frequency: frequency ?? 'daily',
      expiresAt: toStatusEnum() == BdappsSubscriptionStatus.active
          ? DateTime.now().add(const Duration(days: 1))
          : null,
      referenceNo: referenceNo,
      rawStatusCode: statusCode,
      rawStatusDetail: statusDetail,
    );
  }

  /// Converts DTO to pure domain `OtpRequestEntity`.
  OtpRequestEntity toOtpEntity({required String targetMsisdn}) {
    return OtpRequestEntity(
      referenceNo: referenceNo ?? 'REF_DEV_TEST',
      statusCode: statusCode,
      statusDetail: statusDetail,
      subscriberId: subscriberId ?? targetMsisdn,
    );
  }
}
