import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_button.dart';
import 'package:skillbridge_ai/core/widgets/skillbridge_card.dart';
import 'package:skillbridge_ai/features/auth/presentation/controllers/auth_controller.dart';
import 'package:skillbridge_ai/features/auth/presentation/screens/landing_auth_screen.dart';
import 'package:skillbridge_ai/features/feed/presentation/screens/feed_screen.dart';
import 'package:skillbridge_ai/features/mentor/presentation/screens/mentor_screen.dart';
import 'package:skillbridge_ai/features/roadmap/presentation/screens/roadmap_screen.dart';
import 'package:skillbridge_ai/features/showcase/presentation/screens/showcase_screen.dart';
import 'package:skillbridge_ai/features/subscription/presentation/screens/subscription_settings_screen.dart';
import 'package:skillbridge_ai/features/subscription/presentation/widgets/bdapps_paywall_modal.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  final authState = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/feed',
    redirect: (context, state) {
      final user = authState.value;
      final isGoingToAuth = state.matchedLocation == '/auth';

      if (user == null && !isGoingToAuth) {
        return '/auth';
      }
      if (user != null && isGoingToAuth) {
        return '/feed';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const LandingAuthScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _ResponsiveAppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/feed',
                builder: (context, state) => const FeedScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/roadmaps',
                builder: (context, state) => const RoadmapScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/mentor',
                builder: (context, state) => const MentorScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/showcase',
                builder: (context, state) => const ShowcaseScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const _ProfileDashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'subscription',
                    builder: (context, state) {
                      final phone = state.extra as String? ?? 'tel:88018xxxxxxxx';
                      return SubscriptionSettingsScreen(msisdn: phone);
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _ResponsiveAppShell extends StatelessWidget {
  const _ResponsiveAppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width < 600) {
      return Scaffold(
        body: navigationShell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          backgroundColor: SkillBridgeColors.surfaceCard,
          indicatorColor: SkillBridgeColors.accentIndigo.withOpacity(0.2),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dynamic_feed), label: 'Feed'),
            NavigationDestination(icon: Icon(Icons.route), label: 'Roadmaps'),
            NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'AI Mentor'),
            NavigationDestination(icon: Icon(Icons.hub), label: 'Showcase'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      );
    } else {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
              backgroundColor: SkillBridgeColors.surfaceCard,
              indicatorColor: SkillBridgeColors.accentIndigo.withOpacity(0.2),
              selectedIconTheme: const IconThemeData(color: SkillBridgeColors.accentIndigo),
              unselectedIconTheme: const IconThemeData(color: SkillBridgeColors.textSecondary),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.dynamic_feed), label: Text('Feed')),
                NavigationRailDestination(icon: Icon(Icons.route), label: Text('Roadmaps')),
                NavigationRailDestination(icon: Icon(Icons.auto_awesome), label: Text('AI Mentor')),
                NavigationRailDestination(icon: Icon(Icons.hub), label: Text('Showcase')),
                NavigationRailDestination(icon: Icon(Icons.person), label: Text('Profile')),
              ],
            ),
            const VerticalDivider(width: 1, color: SkillBridgeColors.borderGlass),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }
  }
}

class _ProfileDashboardScreen extends ConsumerWidget {
  const _ProfileDashboardScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userState = ref.watch(authControllerProvider);
    final user = userState.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Developer Profile & Metrics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: SkillBridgeColors.errorRose),
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SkillBridgeCard(
              topAccentColor: user?.isPremium == true ? SkillBridgeColors.bdappsEmerald : SkillBridgeColors.accentIndigo,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: SkillBridgeColors.accentIndigo.withOpacity(0.2),
                    child: Text(
                      user?.fullName.isNotEmpty == true ? user!.fullName.substring(0, 1).toUpperCase() : 'S',
                      style: SkillBridgeTypography.textTheme.headlineMedium?.copyWith(color: SkillBridgeColors.accentIndigo),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(user?.fullName ?? 'Developer Profile', style: SkillBridgeTypography.textTheme.headlineMedium),
                  Text('@${user?.username ?? "unknown"}', style: SkillBridgeTypography.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: user?.isPremium == true
                          ? SkillBridgeColors.bdappsEmerald.withOpacity(0.15)
                          : SkillBridgeColors.obsidianBackground,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: user?.isPremium == true ? SkillBridgeColors.bdappsEmerald : SkillBridgeColors.borderGlass,
                      ),
                    ),
                    child: Text(
                      user?.isPremium == true ? '✨ SkillBridge Premium (bdapps Carrier Billing)' : '🚀 Free Tier Account',
                      style: TextStyle(
                        color: user?.isPremium == true ? SkillBridgeColors.bdappsEmerald : SkillBridgeColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: SkillBridgeCard(
                    child: Column(
                      children: [
                        const Text('🔥 Daily Streak', style: TextStyle(color: SkillBridgeColors.textSecondary)),
                        const SizedBox(height: 8),
                        Text('${user?.currentStreak ?? 0} Days', style: SkillBridgeTypography.textTheme.headlineMedium?.copyWith(color: SkillBridgeColors.streakAmber)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SkillBridgeCard(
                    child: Column(
                      children: [
                        const Text('🎯 Check-Ins', style: TextStyle(color: SkillBridgeColors.textSecondary)),
                        const SizedBox(height: 8),
                        Text('${user?.totalCheckIns ?? 0}', style: SkillBridgeTypography.textTheme.headlineMedium),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (user?.isPremium != true)
              SkillBridgeCard(
                topAccentColor: SkillBridgeColors.bdappsEmerald,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Upgrade to SkillBridge Premium', style: SkillBridgeTypography.textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text(
                      'Unlock 24/7 AI Code Review Mentorship, custom Gemini roadmaps, and priority recruiter matching.',
                      style: SkillBridgeTypography.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    SkillBridgeButton(
                      label: 'Subscribe Now — BDT 5/Day via bdapps',
                      variant: SkillBridgeButtonVariant.bdappsPay,
                      icon: Icons.rocket_launch,
                      onPressed: () async {
                        final verified = await showModalBottomSheet<bool>(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (ctx) => const BdappsPaywallModal(),
                        );
                        if (verified == true) {
                          await ref.read(authControllerProvider.notifier).upgradeToPremium(user?.phoneMsisdn ?? '88018');
                        }
                      },
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            SkillBridgeButton(
              label: 'Manage bdapps Subscription / Unsubscribe',
              variant: SkillBridgeButtonVariant.secondary,
              icon: Icons.settings_phone,
              onPressed: () => context.go('/profile/subscription', extra: user?.phoneMsisdn ?? 'tel:88018xxxxxxxx'),
            ),
          ],
        ),
      ),
    );
  }
}

