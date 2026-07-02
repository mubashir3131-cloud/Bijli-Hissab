// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:bijli_hisab/app.dart';
import 'package:bijli_hisab/core/constants/app_constants.dart';
import 'package:bijli_hisab/providers/providers.dart';
import 'package:bijli_hisab/repositories/tariff_repository.dart';
import 'package:bijli_hisab/repositories/auth_repository.dart';
import 'package:bijli_hisab/models/tariff_slab_model.dart';

void main() {
  testWidgets('App root loads without errors', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.prefThemeMode: 'light',
      AppConstants.prefLocale: 'en',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          tariffRepositoryProvider.overrideWithValue(_FakeTariffRepository()),
        ],
        child: const BijliHisabApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BijliHisabApp), findsOneWidget);
  });
}

class _FakeTariffRepository implements TariffRepository {
  @override
  Future<void> initialize() async {}

  @override
  TariffConfig getTariffConfig(String disco, String category) {
    return DefaultTariffs.getDefault(disco, category);
  }

  @override
  Stream<TariffConfig?> watchFirestoreTariff(String disco, String category) {
    return const Stream.empty();
  }

  @override
  Future<void> refresh() async {}
}

class _FakeAuthRepository implements AuthRepository {
  @override
  Stream<User?> get authStateChanges => const Stream.empty();

  @override
  User? get currentUser => null;

  @override
  Future<UserCredential> signInAnonymously() async {
    throw Exception('Firebase auth is not available in widget tests');
  }

  @override
  Future<UserCredential> signInWithEmail(
      {required String email, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<UserCredential> createEmailAccount(
      {required String email, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<UserCredential?> signInWithGoogle() {
    throw UnimplementedError();
  }

  @override
  Future<UserCredential?> linkAnonymousToGoogle() {
    throw UnimplementedError();
  }

  @override
  Future<UserCredential> linkAnonymousToEmail(
      {required String email, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<void> sendPasswordResetEmail(String email) async {}
}
