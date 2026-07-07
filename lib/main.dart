// lib/main.dart

import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'providers/providers.dart';
import 'repositories/auth_repository.dart';
import 'repositories/local/local_data_repository.dart';
import 'repositories/tariff_repository.dart';

Future<void> main() async {
  await runZonedGuarded<Future<void>>(() async {
    WidgetsFlutterBinding.ensureInitialized();

    var firebaseReady = false;
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      if (!kIsWeb && firebaseReady) {
        FirebaseCrashlytics.instance.recordFlutterFatalError(details);
      }
    };

    // Lock to portrait mode on mobile only. Waiting for this on Flutter Web can
    // leave Chrome on a blank white page on some versions/renderers.
    if (!kIsWeb) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    }

    final prefs = await SharedPreferences.getInstance();

    // Web/dev fallback: this app's firebase_options.dart intentionally has no
    // web Firebase config yet. Use local SharedPreferences-backed repositories
    // so the complete user flow can be tested in Chrome instead of crashing at
    // startup with a blank page.
    if (kIsWeb || kDebugMode) {
      _runLocalApp(prefs);
      return;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      firebaseReady = true;
    } catch (_) {
      _runLocalApp(prefs);
      return;
    }

    final tariffRepo = TariffRepository();
    await tariffRepo.initialize();

    runApp(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          tariffRepositoryProvider.overrideWithValue(tariffRepo),
        ],
        child: const BijliHisabApp(),
      ),
    );
  }, (error, stackTrace) {
    runApp(_StartupErrorApp(error: error, stackTrace: stackTrace));
  });
}

void _runLocalApp(SharedPreferences prefs) {
  final localStore = LocalDataStore(prefs);
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        demoModeProvider.overrideWithValue(true),
        authRepositoryProvider.overrideWithValue(_LocalAuthRepository()),
        meterRepositoryProvider
            .overrideWithValue(LocalMeterRepository(localStore)),
        readingRepositoryProvider
            .overrideWithValue(LocalReadingRepository(localStore)),
        billRepositoryProvider
            .overrideWithValue(LocalBillRepository(localStore)),
        alertRepositoryProvider
            .overrideWithValue(LocalAlertRepository(localStore)),
        tariffRepositoryProvider.overrideWithValue(TariffRepository.fallback()),
      ],
      child: const BijliHisabApp(),
    ),
  );
}

class _LocalAuthRepository implements AuthRepository {
  @override
  Stream<User?> get authStateChanges => Stream<User?>.value(null);

  @override
  User? get currentUser => null;

  @override
  Future<UserCredential> signInAnonymously() async {
    throw StateError('Firebase Auth is disabled in local demo mode.');
  }

  @override
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError('Email sign-in requires Firebase config.');
  }

  @override
  Future<UserCredential> createEmailAccount({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError(
        'Email account creation requires Firebase config.');
  }

  @override
  Future<UserCredential?> signInWithGoogle() async {
    throw UnimplementedError('Google sign-in requires Firebase config.');
  }

  @override
  Future<UserCredential?> linkAnonymousToGoogle() async {
    throw UnimplementedError(
        'Google account linking requires Firebase config.');
  }

  @override
  Future<UserCredential> linkAnonymousToEmail({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError('Email account linking requires Firebase config.');
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    throw UnimplementedError('Password reset requires Firebase config.');
  }
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp({required this.error, required this.stackTrace});

  final Object error;
  final StackTrace stackTrace;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bijli Hisab could not start',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'This is usually caused by missing Firebase configuration. '
                    'Run flutterfire configure for production builds, or run on Chrome to use local demo mode.',
                  ),
                  const SizedBox(height: 16),
                  SelectableText(
                    error.toString(),
                    style: const TextStyle(color: Colors.red),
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
