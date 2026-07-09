import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_button.dart';
import 'package:skillbridge_ai/features/subscription/domain/entities/bdapps_subscription_entity.dart';
import 'package:skillbridge_ai/features/subscription/presentation/controllers/subscription_controller.dart';

class BdappsPaywallModal extends ConsumerStatefulWidget {
  const BdappsPaywallModal({super.key});

  @override
  ConsumerState<BdappsPaywallModal> createState() => _BdappsPaywallModalState();
}

class _BdappsPaywallModalState extends ConsumerState<BdappsPaywallModal> {
  final _phoneController = TextEditingController(text: '88018');
  final _otpController = TextEditingController();
  bool _isOtpSent = false;
  String? _referenceNo;
  String? _errorMessage;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _handleRequestOtp() async {
    setState(() => _errorMessage = null);
    if (_phoneController.text.trim().length < 11) {
      setState(() => _errorMessage = 'Please enter a valid Bangladeshi mobile number (e.g., 88018xxxxxxxx).');
      return;
    }
    try {
      final result = await ref.read(subscriptionControllerProvider.notifier).requestOtp(_phoneController.text.trim());
      setState(() {
        _isOtpSent = true;
        _referenceNo = result.referenceNo;
      });
    } catch (e) {
      setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
    }
  }

  Future<void> _handleVerifyOtp() async {
    setState(() => _errorMessage = null);
    if (_otpController.text.trim().length != 6 || _referenceNo == null) {
      setState(() => _errorMessage = 'Please enter the 6-digit OTP code sent to your mobile.');
      return;
    }
    try {
      final sub = await ref.read(subscriptionControllerProvider.notifier).verifyOtp(
            referenceNo: _referenceNo!,
            otp: _otpController.text.trim(),
          );
      if (sub.status == BdappsSubscriptionStatus.active && mounted) {
        Navigator.of(context).pop(true); // Return success state
      }
    } catch (e) {
      setState(() => _errorMessage = e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final subState = ref.watch(subscriptionControllerProvider);
    final isLoading = subState.isLoading;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 28,
        bottom: MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      decoration: const BoxDecoration(
        color: SkillBridgeColors.surfaceCard,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: SkillBridgeColors.bdappsEmerald, width: 2)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: SkillBridgeColors.bdappsEmerald.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.rocket_launch, color: SkillBridgeColors.bdappsEmerald, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'SkillBridge Premium',
                      style: SkillBridgeTypography.textTheme.headlineMedium?.copyWith(fontSize: 20),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: SkillBridgeColors.textSecondary),
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _isOtpSent
                  ? 'Enter the 6-digit verification code sent via SMS to ${_phoneController.text} by bdapps.'
                  : 'Unlock unlimited AI Adaptive Roadmaps, 24/7 AI Mentorship, Code Reviews, and Priority Showcase Placement.',
              style: SkillBridgeTypography.textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            if (!_isOtpSent) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: SkillBridgeColors.obsidianBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: SkillBridgeColors.borderGlass),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified, color: SkillBridgeColors.bdappsEmerald, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Direct Carrier Billing via Robi / Airtel / BL / GP.\nOnly BDT 5/Day (+VAT). No credit card needed.',
                        style: SkillBridgeTypography.textTheme.bodySmall?.copyWith(color: SkillBridgeColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: SkillBridgeTypography.textTheme.bodyLarge,
                decoration: InputDecoration(
                  labelText: 'Bangladeshi Mobile Number',
                  hintText: '88018xxxxxxxx',
                  labelStyle: const TextStyle(color: SkillBridgeColors.textSecondary),
                  filled: true,
                  fillColor: SkillBridgeColors.obsidianBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: SkillBridgeColors.borderGlass),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: SkillBridgeColors.borderGlass),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: SkillBridgeColors.bdappsEmerald),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SkillBridgeButton(
                label: 'Subscribe — BDT 5 / Day',
                variant: SkillBridgeButtonVariant.bdappsPay,
                icon: Icons.sim_card,
                isLoading: isLoading,
                onPressed: _handleRequestOtp,
              ),
            ] else ...[
              TextField(
                controller: _otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                style: SkillBridgeTypography.textTheme.headlineMedium?.copyWith(letterSpacing: 8),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  labelText: '6-Digit OTP Code',
                  counterText: '',
                  filled: true,
                  fillColor: SkillBridgeColors.obsidianBackground,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: SkillBridgeColors.borderGlass),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: SkillBridgeColors.bdappsEmerald),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SkillBridgeButton(
                label: 'Verify & Unlock Premium',
                variant: SkillBridgeButtonVariant.bdappsPay,
                icon: Icons.check_circle_outline,
                isLoading: isLoading,
                onPressed: _handleVerifyOtp,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => setState(() => _isOtpSent = false),
                child: const Text('Change Phone Number', style: TextStyle(color: SkillBridgeColors.textSecondary)),
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                style: const TextStyle(color: SkillBridgeColors.errorRose, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 14),
            Text(
              '🔒 100% bdapps Compliant. You can unsubscribe at any time with 1-click in Profile Settings.',
              style: SkillBridgeTypography.textTheme.bodySmall?.copyWith(fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
