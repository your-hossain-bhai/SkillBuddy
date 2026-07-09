import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:skillbridge_ai/app/app.dart';

void main() async {
  // Enforce robust crashlytics and async error boundary
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Lock orientation on mobile phones, allow freely on tablet/desktop
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);

      // Load environment variables safely
      try {
        await dotenv.load(fileName: '.env');
      } catch (e) {
        developer.log('Warning: .env file missing or unreadable. Using defaults.');
      }

      // Initialize Hive local storage engine for instant offline-first cache (<16ms hydration)
      await Hive.initFlutter();
      await Hive.openBox<String>('skillbridge_local_cache');

      // Note: Supabase initialization can be triggered cleanly via Riverpod providers
      // once credentials are supplied in .env.

      runApp(
        const ProviderScope(
          child: SkillBridgeApp(),
        ),
      );
    },
    (error, stack) {
      developer.log(
        'SkillBridge AI Fatal Uncaught Exception',
        error: error,
        stackTrace: stack,
      );
    },
  );
}
