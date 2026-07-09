import 'package:skillbridge_ai/features/subscription/domain/entities/bdapps_subscription_entity.dart';
import 'package:skillbridge_ai/features/subscription/domain/entities/otp_request_entity.dart';

/// Abstract repository contract for bdapps Telco Carrier Billing & OTP Gateway.
abstract class BdappsRepository {
  /// Initiates an OTP verification request to the subscriber's MSISDN (`tel:88018...`).
  /// Corresponds to Swagger `POST /otp/request`.
  Future<OtpRequestEntity> requestOtp({required String msisdn});

  /// Verifies the 6-digit OTP entered by the subscriber using the reference number.
  /// Corresponds to Swagger `POST /otp/verify`.
  Future<BdappsSubscriptionEntity> verifyOtp({
    required String referenceNo,
    required String otp,
  });

  /// Handles direct user subscription (`1`) or unsubscription (`0`) via carrier billing.
  /// Corresponds to Swagger `POST /subscription/send`.
  Future<BdappsSubscriptionEntity> sendUserSubscription({
    required String msisdn,
    required bool isSubscribe,
  });

  /// Retrieves the current active subscription status from the telco gateway.
  /// Corresponds to Swagger `POST /subscription/getStatus`.
  Future<BdappsSubscriptionEntity> getSubscriptionStatus({
    required String msisdn,
  });
}
