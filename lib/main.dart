import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/health_provider.dart';
import 'providers/wound_provider.dart';
import 'providers/doctor_provider.dart';
import 'providers/notification_provider.dart';
import 'screens/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Using explicit FirebaseOptions (via firebase_options.dart) instead of a
  // bare Firebase.initializeApp() call. This is the FlutterFire-recommended
  // approach: it does not depend on Android's google-services.json auto-init
  // timing, so initialization is deterministic on every platform.
  //
  // lib/firebase_options.dart ships with placeholder values so the project
  // compiles immediately after cloning. Replace it with your real project's
  // values (see lib/firebase_options.dart.example for instructions) before
  // running the app — otherwise Firebase calls will fail with real-looking
  // but invalid credentials, which is a config problem, not a code bug.
  FirebaseInitError? initError;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    initError = FirebaseInitError(e.toString());
    debugPrint('Firebase failed to initialize: $e');
  }

  // IMPORTANT: if Firebase failed to initialize, we do NOT launch the normal
  // app. AuthProvider, HealthProvider, WoundProvider, etc. all touch
  // FirebaseAuth/Firestore/Storage as soon as they're constructed — running
  // them against an app with no default Firebase app registered is exactly
  // what produces the confusing "[core/no-app] No Firebase App '[DEFAULT]'
  // has been created" error deep inside a provider. Showing a clear setup
  // screen instead makes the real problem (missing/invalid Firebase config)
  // obvious immediately.
  if (initError != null) {
    runApp(FirebaseSetupRequiredApp(error: initError));
    return;
  }

  runApp(const HealthMonitoringApp());
}

/// Simple holder so the error screen has something readable to show.
class FirebaseInitError {
  final String message;
  FirebaseInitError(this.message);
}

/// Shown instead of the real app when Firebase could not initialize. This is
/// intentionally a dead end (no navigation into the rest of the app) so a
/// misconfigured project fails loudly and immediately, rather than crashing
/// later inside an arbitrary Firebase-dependent screen.
class FirebaseSetupRequiredApp extends StatelessWidget {
  final FirebaseInitError error;
  const FirebaseSetupRequiredApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.cloud_off_rounded,
                      size: 56, color: AppColors.danger),
                  const SizedBox(height: 16),
                  const Text(
                    'Firebase is not configured',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'This app could not connect to Firebase. This almost '
                    'always means lib/firebase_options.dart and/or '
                    'android/app/google-services.json still contain '
                    'placeholder values instead of your real Firebase '
                    'project\'s configuration.\n\n'
                    'See README.md ("Configure Firebase") for the exact '
                    'steps, then rebuild the app.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, height: 1.4),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      error.message,
                      style: const TextStyle(
                          fontSize: 11,
                          fontFamily: 'monospace',
                          color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HealthMonitoringApp extends StatelessWidget {
  const HealthMonitoringApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HealthProvider()),
        ChangeNotifierProvider(create: (_) => WoundProvider()),
        ChangeNotifierProvider(create: (_) => DoctorProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        title: 'HealthCare+',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
