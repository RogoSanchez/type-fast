import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/auth/domain/entities/user_profile.dart';
import 'package:type_fast/features/auth/domain/repositories/auth_repository.dart';
import 'package:type_fast/features/splash/presentation/screens/splash_screen.dart';

import 'helpers/l10n_test_utils.dart';

/// Repositorio de auth que nunca resuelve `authStateChanges()` (simula
/// conexión mala/nula) y registra si se llamó a `signOut()`.
class _NeverResolvingAuthRepository implements AuthRepository {
  bool signOutCalled = false;

  @override
  Stream<UserProfile?> authStateChanges() => const Stream<UserProfile?>.empty();

  @override
  Future<UserProfile?> signInAsGuest() async => null;

  @override
  Future<UserProfile?> signInWithEmail(String email, String password) async =>
      null;

  @override
  Future<UserProfile?> signInWithGoogle() async => null;

  @override
  Future<UserProfile?> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async =>
      null;

  @override
  Future<void> updateAvatarId(String avatarId) async {}

  @override
  Future<void> addCoins(int delta) async {}

  @override
  Future<void> unlockAvatar(String avatarId, int price) async {}

  @override
  Future<void> updateDisplayName(String displayName) async {}

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> signOut() async {
    signOutCalled = true;
  }

  @override
  Future<void> deleteAccount() async {}
}

Widget _app(GoRouter router, ProviderContainer container) => UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: kTestLocalizationsDelegates(),
        supportedLocales: kTestSupportedLocales,
        locale: kTestLocale,
      ),
    );

void main() {
  testWidgets(
    'sin resolución de sesión (red mala/nula), navega a /login tras el '
    'timeout sin cerrar sesión',
    (tester) async {
      final fakeAuth = _NeverResolvingAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fakeAuth)],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        initialLocation: '/splash',
        routes: [
          GoRoute(
            path: '/splash',
            builder: (context, state) => const SplashScreen(),
          ),
          GoRoute(
            path: '/login',
            builder: (context, state) => const Scaffold(body: Text('LOGIN')),
          ),
          GoRoute(
            path: '/home',
            builder: (context, state) => const Scaffold(body: Text('HOME')),
          ),
        ],
      );

      await tester.pumpWidget(_app(router, container));
      await tester.pump();

      // Antes de vencer el timeout de seguridad, sigue en el splash.
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('LOGIN'), findsNothing);

      // Al vencer el timeout de seguridad (6s), navega a /login aunque la
      // sesión nunca haya resuelto.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      expect(find.text('LOGIN'), findsOneWidget);
      expect(fakeAuth.signOutCalled, isFalse);
    },
  );
}
