import 'package:freezed_annotation/freezed_annotation.dart';

part 'bdapps_subscription_entity.freezed.dart';

enum BdappsSubscriptionStatus { active, cancelled, expired, pendingOtp, unregistered }

@freezed
class BdappsSubscriptionEntity with _$BdappsSubscriptionEntity {
  const factory BdappsSubscriptionEntity({
    required String subscriberId,
    required String applicationId,
    required BdappsSubscriptionStatus status,
    required String frequency,
    required DateTime? expiresAt,
    String? referenceNo,
    String? rawStatusCode,
    String? rawStatusDetail,
  }) = _BdappsSubscriptionEntity;
}
