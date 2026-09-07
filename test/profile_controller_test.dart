import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/auth/data/repositories/user_prefs_repository.dart';
import 'package:type_fast/features/auth/domain/avatar_purchase_exception.dart';
import 'package:type_fast/features/auth/domain/entities/user_profile.dart';
import 'package:type_fast/features/auth/domain/repositories/auth_repository.dart';
import 'package:type_fast/features/profile/application/profile_controller.dart';
import 'package:type_fast/features/profile/domain/avatar_options.dart';

import 'helpers/fakes.dart';

/// Doble mínimo de [AuthRepository]: solo `unlockAvatar` tiene lógica (usada
/// por `ProfileController.purchaseAvatar`), el resto son no-ops porque
/// `currentUserProvider` se sobreescribe aparte en cada test.
class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.coins = 0, Set<String>? unlockedAvatarIds})
      : unlockedAvatarIds = unlockedAvatarIds ?? {'default'};

  int coins;
  Set<String> unlockedAvatarIds;

  @override
  Stream<UserProfile?> authStateChanges() => const Stream.empty();

  @override
  Future<UserProfile?> signInWithGoogle() async => null;

  @override
  Future<UserProfile?> signInWithEmail(String email, String password) async =>
      null;

  @override
  Future<UserProfile?> signUpWithEmail(
    String email,
    String password,
    String displayName,
  ) async =>
      null;

  @override
  Future<void> updateDisplayName(String displayName) async {}

  @override
  Future<void> updateAvatarId(String avatarId) async {}

  @override
  Future<void> addCoins(int delta) async {
    coins += delta;
  }

  @override
  Future<UserProfile?> signInAsGuest() async => null;

  @override
  Future<void> sendPasswordResetEmail(String email) async {}

  @override
  Future<void> signOut() async {}

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<void> unlockAvatar(String avatarId, int price) async {
    if (unlockedAvatarIds.contains(avatarId)) {
      throw const AvatarAlreadyOwnedException();
    }
    if (coins < price) {
      throw const InsufficientCoinsException();
    }
    coins -= price;
    unlockedAvatarIds = {...unlockedAvatarIds, avatarId};
  }
}

const _fox = AvatarOption(
  id: 'fox',
  category: AvatarCategory.robots,
  price: 500,
);

/// `ProfileView.resolve` es la función pura que unifica la precedencia
/// nube-vs-local que antes estaba copiada en 3 pantallas.
void main() {
  group('ProfileView.resolve — precedencia de nombre', () {
    test('conectado: usa el nombre de la nube', () {
      final view = ProfileView.resolve(
        user: const UserProfile(id: 'u1', displayName: 'Ana', isGuest: false),
        prefs: const UserPrefs(displayName: 'LocalAna'),
      );

      expect(view.displayName, 'Ana');
      expect(view.isConnected, isTrue);
    });

    test('conectado sin nombre en la nube: cae al local', () {
      final view = ProfileView.resolve(
        user: const UserProfile(id: 'u1', displayName: '  ', isGuest: false),
        prefs: const UserPrefs(displayName: 'LocalAna'),
      );

      expect(view.displayName, 'LocalAna');
    });

    test('invitado: prioriza el nombre local sobre el de la cuenta anónima', () {
      final view = ProfileView.resolve(
        user: const UserProfile(id: 'a1', displayName: 'Invitado', isGuest: true),
        prefs: const UserPrefs(displayName: 'MiApodo'),
      );

      expect(view.displayName, 'MiApodo');
      expect(view.isConnected, isFalse);
    });

    test('invitado sin nombre local: cae al de la cuenta anónima', () {
      final view = ProfileView.resolve(
        user: const UserProfile(id: 'a1', displayName: 'Invitado', isGuest: true),
        prefs: const UserPrefs(displayName: ''),
      );

      expect(view.displayName, 'Invitado');
    });

    test('sin nombre en ninguna fuente: devuelve vacío para que la UI '
        'aplique el fallback localizado', () {
      final view = ProfileView.resolve(
        user: const UserProfile(id: 'a1', displayName: '', isGuest: true),
        prefs: const UserPrefs(displayName: ''),
      );

      expect(view.displayName, isEmpty);
    });

    test('sin usuario resuelto todavía: no es conectado y lo marca', () {
      final view = ProfileView.resolve(
        user: null,
        prefs: const UserPrefs(displayName: 'MiApodo'),
      );

      expect(view.userResolved, isFalse);
      expect(view.isConnected, isFalse);
      expect(view.displayName, 'MiApodo');
    });
  });

  group('ProfileView.resolve — origen de avatar y monedas', () {
    test('conectado: avatar y monedas vienen de la nube', () {
      final view = ProfileView.resolve(
        user: const UserProfile(
          id: 'u1',
          displayName: 'Ana',
          avatarId: 'critter_wolf',
          coins: 750,
          isGuest: false,
        ),
        prefs: const UserPrefs(avatarId: 'fox', coins: 10),
      );

      expect(view.avatarId, 'critter_wolf');
      expect(view.coins, 750);
    });

    test('invitado: avatar y monedas vienen de Hive', () {
      final view = ProfileView.resolve(
        user: const UserProfile(
          id: 'a1',
          displayName: 'Invitado',
          avatarId: 'critter_wolf',
          coins: 750,
          isGuest: true,
        ),
        prefs: const UserPrefs(avatarId: 'fox', coins: 10),
      );

      expect(view.avatarId, 'fox');
      expect(view.coins, 10);
    });

    test('el sonido es siempre local, incluso con cuenta conectada', () {
      final view = ProfileView.resolve(
        user: const UserProfile(id: 'u1', displayName: 'Ana', isGuest: false),
        prefs: const UserPrefs(soundEnabled: false),
      );

      expect(view.soundEnabled, isFalse);
    });
  });

  group('ProfileView.isAvatarUnlocked', () {
    test('el avatar por defecto siempre está desbloqueado', () {
      final view = ProfileView.resolve(
        user: null,
        prefs: const UserPrefs(unlockedAvatarIds: {}),
      );

      expect(view.isAvatarUnlocked('default'), isTrue);
    });

    test('un avatar no comprado no está desbloqueado', () {
      final view = ProfileView.resolve(
        user: null,
        prefs: const UserPrefs(),
      );

      expect(view.isAvatarUnlocked('fox'), isFalse);
    });

    test('un avatar ya comprado está desbloqueado', () {
      final view = ProfileView.resolve(
        user: null,
        prefs: const UserPrefs(unlockedAvatarIds: {'default', 'fox'}),
      );

      expect(view.isAvatarUnlocked('fox'), isTrue);
    });
  });

  group('ProfileController.purchaseAvatar — invitado (Hive)', () {
    late FakeUserPrefsRepository prefsRepo;
    late ProviderContainer container;

    setUp(() async {
      prefsRepo = FakeUserPrefsRepository()..coins = 500;
      container = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWith(
            (ref) => Stream.value(
              const UserProfile(
                id: 'a1',
                displayName: 'Invitado',
                isGuest: true,
              ),
            ),
          ),
          userPrefsRepositoryProvider.overrideWithValue(prefsRepo),
        ],
      );
      // `_isConnected` lee `currentUserProvider` de forma síncrona: hay que
      // esperar la primera emisión del stream antes de comprar, si no
      // arranca en `null` (todavía no conectado) sin importar el override.
      await container.read(currentUserProvider.future);
    });

    tearDown(() => container.dispose());

    test('con monedas suficientes descuenta el precio y desbloquea', () async {
      await container.read(profileControllerProvider).purchaseAvatar(_fox);

      expect(prefsRepo.coins, 0);
      expect(prefsRepo.unlockedAvatarIds, contains('fox'));
    });

    test('sin monedas suficientes lanza y no descuenta', () async {
      prefsRepo.coins = 100;

      await expectLater(
        () => container.read(profileControllerProvider).purchaseAvatar(_fox),
        throwsA(isA<InsufficientCoinsException>()),
      );
      expect(prefsRepo.coins, 100);
      expect(prefsRepo.unlockedAvatarIds, isNot(contains('fox')));
    });

    test('ya comprado lanza AvatarAlreadyOwnedException', () async {
      prefsRepo.unlockedAvatarIds = {'default', 'fox'};

      await expectLater(
        () => container.read(profileControllerProvider).purchaseAvatar(_fox),
        throwsA(isA<AvatarAlreadyOwnedException>()),
      );
    });
  });

  group('ProfileController.purchaseAvatar — conectado (Firebase)', () {
    late _FakeAuthRepository authRepo;
    late ProviderContainer container;

    Future<void> buildContainer() async {
      container = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWith(
            (ref) => Stream.value(
              const UserProfile(id: 'u1', displayName: 'Ana', isGuest: false),
            ),
          ),
          authRepositoryProvider.overrideWithValue(authRepo),
        ],
      );
      // Ver comentario equivalente en el grupo de invitado: hay que esperar
      // la primera emisión antes de que `_isConnected` la lea.
      await container.read(currentUserProvider.future);
    }

    tearDown(() => container.dispose());

    test('con monedas suficientes descuenta el precio y desbloquea', () async {
      authRepo = _FakeAuthRepository(coins: 500);
      await buildContainer();

      await container.read(profileControllerProvider).purchaseAvatar(_fox);

      expect(authRepo.coins, 0);
      expect(authRepo.unlockedAvatarIds, contains('fox'));
    });

    test('sin monedas suficientes lanza y no descuenta', () async {
      authRepo = _FakeAuthRepository(coins: 100);
      await buildContainer();

      await expectLater(
        () => container.read(profileControllerProvider).purchaseAvatar(_fox),
        throwsA(isA<InsufficientCoinsException>()),
      );
      expect(authRepo.coins, 100);
    });

    test('ya comprado lanza AvatarAlreadyOwnedException', () async {
      authRepo = _FakeAuthRepository(
        coins: 500,
        unlockedAvatarIds: {'default', 'fox'},
      );
      await buildContainer();

      await expectLater(
        () => container.read(profileControllerProvider).purchaseAvatar(_fox),
        throwsA(isA<AvatarAlreadyOwnedException>()),
      );
    });
  });
}
