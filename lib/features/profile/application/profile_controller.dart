import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/audio/bg_music.dart';
import '../../../core/audio/neo_button_sound.dart';
import '../../../core/providers.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/data/repositories/user_prefs_repository.dart';
import '../../auth/domain/entities/user_profile.dart';
import '../domain/avatar_options.dart';

/// Datos del perfil ya resueltos entre la nube y el almacenamiento local.
///
/// Las pantallas no vuelven a decidir de dónde sale cada campo: ese branching
/// (`isConnected ? nube : Hive`) vive solo acá.
@immutable
class ProfileView {
  const ProfileView({
    required this.displayName,
    required this.avatarId,
    required this.coins,
    required this.soundEnabled,
    required this.isConnected,
    required this.userResolved,
    required this.unlockedAvatarIds,
  });

  /// Nombre visible ya resuelto. Puede venir **vacío** si no hay ninguno
  /// guardado: el fallback final (`profileDefaultName`) es un texto localizado
  /// y por eso lo aplica la UI, no el dominio.
  final String displayName;

  final String avatarId;
  final int coins;
  final bool soundEnabled;

  /// `true` con cuenta real (no invitado).
  final bool isConnected;

  /// `false` mientras el stream de auth todavía no emitió. Lo usa la pantalla
  /// de ajustes para sembrar el campo de nombre una sola vez.
  final bool userResolved;

  /// Avatares desbloqueados/comprados, ya resueltos entre la nube y Hive.
  final Set<String> unlockedAvatarIds;

  /// `true` si [avatarId] es seleccionable sin pagar: el avatar por defecto
  /// siempre lo es, el resto solo si ya fue comprado.
  bool isAvatarUnlocked(String avatarId) =>
      avatarId == 'default' || unlockedAvatarIds.contains(avatarId);

  /// Resuelve la vista a partir de las dos fuentes. Función pura: es el núcleo
  /// testeable de la precedencia de nombre.
  ///
  /// - Conectado: nombre de la nube y, si está vacío, el local.
  /// - Invitado: nombre local y, si está vacío, el de la cuenta anónima.
  static ProfileView resolve({
    required UserProfile? user,
    required UserPrefs prefs,
  }) {
    final isConnected = user != null && !user.isGuest;

    final String displayName;
    if (isConnected) {
      displayName = user.displayName.trim().isNotEmpty
          ? user.displayName
          : prefs.displayName;
    } else {
      displayName = prefs.displayName.trim().isNotEmpty
          ? prefs.displayName
          : (user?.displayName ?? '');
    }

    return ProfileView(
      displayName: displayName,
      avatarId: isConnected ? user.avatarId : prefs.avatarId,
      coins: isConnected ? user.coins : prefs.coins,
      soundEnabled: prefs.soundEnabled,
      isConnected: isConnected,
      userResolved: user != null,
      unlockedAvatarIds:
          isConnected ? user.unlockedAvatarIds : prefs.unlockedAvatarIds,
    );
  }
}

/// Perfil resuelto (nube + local) listo para renderizar.
///
/// El estado de carga/error lo marca `userPrefsProvider`; el usuario se lee
/// como valor nullable porque la UI ya trataba "sin sesión" y "todavía
/// cargando" del mismo modo.
final profileViewProvider = Provider<AsyncValue<ProfileView>>((ref) {
  final user = ref.watch(currentUserProvider).value;
  return ref.watch(userPrefsProvider).whenData(
        (prefs) => ProfileView.resolve(user: user, prefs: prefs),
      );
});

/// Escrituras del perfil: deciden solas si el dato va a la nube o a Hive.
class ProfileController {
  ProfileController(this._ref);

  final Ref _ref;

  bool get _isConnected {
    final user = _ref.read(currentUserProvider).value;
    return user != null && !user.isGuest;
  }

  /// Guarda el nombre visible. Ignora un nombre vacío.
  Future<void> saveDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    if (_isConnected) {
      await _ref.read(authControllerProvider.notifier).updateDisplayName(trimmed);
    } else {
      await _ref.read(userPrefsRepositoryProvider).setDisplayName(trimmed);
      _ref.invalidate(userPrefsProvider);
    }
  }

  Future<void> selectAvatar(String avatarId) async {
    if (_isConnected) {
      await _ref.read(authControllerProvider.notifier).updateAvatarId(avatarId);
    } else {
      await _ref.read(userPrefsRepositoryProvider).setAvatarId(avatarId);
      _ref.invalidate(userPrefsProvider);
    }
  }

  Future<void> setSoundEnabled(bool enabled) async {
    BgMusic.setEnabled(enabled);
    NeoButtonSound.setEnabled(enabled);
    await _ref.read(userPrefsRepositoryProvider).setSoundEnabled(enabled);
    _ref.invalidate(userPrefsProvider);
  }

  /// Compra [option] descontando su precio en monedas y desbloqueándolo de
  /// forma persistente (nube o Hive según la sesión).
  ///
  /// Deja subir `InsufficientCoinsException`/`AvatarAlreadyOwnedException`
  /// sin atraparlas: la UI decide qué mensaje mostrar en cada caso.
  Future<void> purchaseAvatar(AvatarOption option) async {
    try {
      if (_isConnected) {
        await _ref
            .read(authRepositoryProvider)
            .unlockAvatar(option.id, option.price);
      } else {
        await _ref
            .read(userPrefsRepositoryProvider)
            .unlockAvatarLocally(option.id, option.price);
      }
    } finally {
      // Refresca el saldo/desbloqueo mostrado aunque la compra haya
      // fallado, por si la excepción llegó después de una escritura parcial.
      if (_isConnected) {
        _ref.invalidate(currentUserProvider);
      } else {
        _ref.invalidate(userPrefsProvider);
      }
    }
  }
}

final profileControllerProvider = Provider<ProfileController>(
  (ref) => ProfileController(ref),
);
