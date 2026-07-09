import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_button.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_card.dart';
import 'package:skillbridge_ai/features/subscription/domain/entities/bdapps_subscription_entity.dart';
import 'package:skillbridge_ai/features/subscription/presentation/controllers/subscription_controller.dart';

class SubscriptionSettingsScreen extends ConsumerStatefulWidget {
  const SubscriptionSettingsScreen({this.msisdn = 'tel:88018xxxxxxxx', super.key});

  final String msisdn;

  @override
  ConsumerState<SubscriptionSettingsScreen> createState() => _SubscriptionSettingsScreenState();
}

class _SubscriptionSettingsScreenState extends ConsumerState<SubscriptionSettingsScreen> {
  String? _statusMessage;

  Future<void> _handleCancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SkillBridgeColors.surfaceCard,
        title: const Text('Cancel Subscription?', style: TextStyle(color: SkillBridgeColors.textPrimary)),
        content: const Text(
          'If you cancel your bdapps carrier subscription, you will immediately downgrade to the Free Tier. '
          'You will lose access to unlimited AI Roadmaps and 24/7 AI Code Review Mentorship.',
          style: TextStyle(color: SkillBridgeColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep Premium', style: TextStyle(color: SkillBridgeColors.bdappsEmerald)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Confirm Unsubscribe', style: TextStyle(color: SkillBridgeColors.errorRose)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final result = await ref.read(subscriptionControllerProvider.notifier).cancelSubscription(widget.msisdn);
        setState(() {
          _statusMessage = 'Subscription successfully cancelled (${result.rawStatusDetail}). Downgraded to Free Tier.';
        });
      } catch (e) {
        setState(() {
          _statusMessage = 'Failed to unsubscribe: ${e.toString().replaceAll('Exception: ', '')}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final subState = ref.watch(subscriptionControllerProvider);
    final isLoading = subState.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('bdapps Carrier Billing Settings')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SkillBridgeCard(
              topAccentColor: SkillBridgeColors.bdappsEmerald,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_user, color: SkillBridgeColors.bdappsEmerald, size: 28),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SkillBridge Premium Status',
                            style: SkillBridgeTypography.textTheme.titleMedium,
                          ),
                          Text(
                            'Subscriber: ${widget.msisdn}',
                            style: SkillBridgeTypography.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: SkillBridgeColors.borderGlass),
                  const SizedBox(height: 16),
                  Text(
                    'Billing Frequency: Daily (BDT 5 + VAT)\nGateway: developer.bdapps.com (Robi / Airtel / BL / GP)',
                    style: SkillBridgeTypography.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_statusMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: SkillBridgeColors.obsidianBackground,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: SkillBridgeColors.borderGlass),
                ),
                child: Text(
                  _statusMessage!,
                  style: const TextStyle(color: SkillBridgeColors.textPrimary),
                ),
              ),
              const SizedBox(height: 20),
            ],
            const Spacer(),
            Text(
              'Per bdapps compliance regulations, subscribers must be able to cancel their daily subscription at any time.',
              style: SkillBridgeTypography.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            SkillBridgeButton(
              label: 'Cancel Subscription (Unsubscribe)',
              variant: SkillBridgeButtonVariant.secondary,
              icon: Icons.cancel_outlined,
              isLoading: isLoading,
              onPressed: _handleCancel,
            ),
          ],
        ),
      ),
    );
  }
}
