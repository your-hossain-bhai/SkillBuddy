import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_button.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_card.dart';
import 'package:skillbridge_ai/features/auth/presentation/controllers/auth_controller.dart';
import 'package:skillbridge_ai/features/subscription/presentation/widgets/bdapps_paywall_modal.dart';

class LandingAuthScreen extends ConsumerStatefulWidget {
  const LandingAuthScreen({super.key});

  @override
  ConsumerState<LandingAuthScreen> createState() => _LandingAuthScreenState();
}

class _LandingAuthScreenState extends ConsumerState<LandingAuthScreen> {
  final _usernameController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController(text: '88018');
  bool _isSigningIn = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleFreeSignIn() async {
    if (_phoneController.text.trim().length < 11) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid Bangladeshi phone number')),
      );
      return;
    }
    setState(() => _isSigningIn = true);
    try {
      await ref.read(authControllerProvider.notifier).signInOrSignUp(
            msisdn: _phoneController.text.trim(),
            username: _usernameController.text.trim(),
            fullName: _fullNameController.text.trim(),
          );
      if (mounted) context.go('/feed');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sign in failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  Future<void> _handlePremiumSubscribeAndSignIn() async {
    final verified = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const BdappsPaywallModal(),
    );

    if (verified == true && mounted) {
      await ref.read(authControllerProvider.notifier).signInOrSignUp(
            msisdn: _phoneController.text.trim(),
            username: _usernameController.text.trim(),
            fullName: _fullNameController.text.trim(),
          );
      await ref.read(authControllerProvider.notifier).upgradeToPremium(_phoneController.text.trim());
      if (mounted) context.go('/feed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: Icon(
                    Icons.hub,
                    size: 56,
                    color: SkillBridgeColors.accentIndigo,
                  ),
                ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack),
                const SizedBox(height: 20),
                Text(
                  'SkillBridge AI',
                  style: SkillBridgeTypography.textTheme.displayLarge?.copyWith(
                    color: SkillBridgeColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ).animate().fadeIn(duration: 300.ms),
                const SizedBox(height: 8),
                Text(
                  'Learn Together. Build Together. Grow Together.',
                  style: SkillBridgeTypography.textTheme.bodyMedium?.copyWith(
                    color: SkillBridgeColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 36),
                SkillBridgeCard(
                  topAccentColor: SkillBridgeColors.accentIndigo,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Developer Identity & Verification',
                        style: SkillBridgeTypography.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _fullNameController,
                        style: SkillBridgeTypography.textTheme.bodyLarge,
                        decoration: InputDecoration(
                          labelText: 'Full Name / Developer Handle',
                          hintText: 'e.g. Tanvir Ahmed',
                          filled: true,
                          fillColor: SkillBridgeColors.obsidianBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: SkillBridgeColors.borderGlass),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _usernameController,
                        style: SkillBridgeTypography.textTheme.bodyLarge,
                        decoration: InputDecoration(
                          labelText: 'GitHub / SkillBridge Handle (@username)',
                          hintText: 'e.g. tanvir_dev',
                          filled: true,
                          fillColor: SkillBridgeColors.obsidianBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: SkillBridgeColors.borderGlass),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: SkillBridgeTypography.textTheme.bodyLarge,
                        decoration: InputDecoration(
                          labelText: 'Bangladeshi Mobile Number (MSISDN)',
                          hintText: '88018xxxxxxxx',
                          filled: true,
                          fillColor: SkillBridgeColors.obsidianBackground,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: SkillBridgeColors.borderGlass),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      SkillBridgeButton(
                        label: 'Unlock Premium & Sign In (BDT 5/Day)',
                        variant: SkillBridgeButtonVariant.bdappsPay,
                        icon: Icons.rocket_launch,
                        isLoading: _isSigningIn,
                        onPressed: _handlePremiumSubscribeAndSignIn,
                      ),
                      const SizedBox(height: 12),
                      SkillBridgeButton(
                        label: 'Continue with Free Tier (Basic Access)',
                        variant: SkillBridgeButtonVariant.secondary,
                        icon: Icons.person_outline,
                        isLoading: _isSigningIn,
                        onPressed: _handleFreeSignIn,
                      ),
                    ],
                  ),
                ).animate().slideY(begin: 0.1, end: 0, duration: 300.ms),
                const SizedBox(height: 24),
                Text(
                  '🇧🇩 Integrated with bdapps Carrier Billing (Robi, Airtel, Banglalink, Grameenphone)',
                  style: SkillBridgeTypography.textTheme.bodySmall?.copyWith(color: SkillBridgeColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
