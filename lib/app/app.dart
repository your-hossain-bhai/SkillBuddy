import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skillbridge_ai/app/router/app_router.dart';
import 'package:skillbridge_ai/app/theme/skillbridge_theme.dart';

/// Top-level application widget for SkillBridge AI.
class SkillBridgeApp extends ConsumerWidget {
  const SkillBridgeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'SkillBridge AI',
      debugShowCheckedModeBanner: false,
      theme: SkillBridgeTheme.darkTheme,
      darkTheme: SkillBridgeTheme.darkTheme,
      themeMode: ThemeMode.dark,
      routerConfig: router,
    );
  }
}
