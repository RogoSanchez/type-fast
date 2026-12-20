import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/errors/avatar_purchase_exception.dart';

/// Preferencias locales del perfil. Funcionan también para invitados,
/// que no tienen backend asociado.
@immutable
class UserPrefs {
  const UserPrefs({
    this.avatarId = 'default',
    this.displayName = '',
    this.soundEnabled = true,
    this.coins = 0,
    this.unlockedAvatarIds = const {'default'},
  });

  /// Ícono seleccionado (id de un asset/IconData predefinido).
  final String avatarId;

  /// Nombre mostrado en el perfil local.
  final String displayName;

  /// Sonido de la app activado/desactivado.
  final bool soundEnabled;

  /// Monedas acumuladas (invitados, sin nube).
  final int coins;

  /// Avatares desbloqueados/comprados (invitados, sin nube).
  final Set<String> unlockedAvatarIds;

  UserPrefs copyWith({
    String? avatarId,
    String? displayName,
    bool? soundEnabled,
    int? coins,
    Set<String>? unlockedAvatarIds,
  }) {
    return UserPrefs(
      avatarId: avatarId ?? this.avatarId,
      displayName: displayName ?? this.displayName,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      coins: coins ?? this.coins,
      unlockedAvatarIds: unlockedAvatarIds ?? this.unlockedAvatarIds,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UserPrefs &&
            other.avatarId == avatarId &&
            other.displayName == displayName &&
            other.soundEnabled == soundEnabled &&
            other.coins == coins &&
            other.unlockedAvatarIds.length == unlockedAvatarIds.length &&
            other.unlockedAvatarIds.containsAll(unlockedAvatarIds);
  }

  @override
  int get hashCode => Object.hash(
        avatarId,
        displayName,
        soundEnabled,
        coins,
        Object.hashAllUnordered(unlockedAvatarIds),
      );
}

/// Persistencia de preferencias locales del perfil en Hive.
class UserPrefsRepository {
  UserPrefsRepository({Box? box}) : _box = box ?? Hive.box('userPrefs');

  final Box _box;

  static const _avatarKey = 'avatarId';
  static const _nameKey = 'displayName';
  static const _soundKey = 'soundEnabled';
  static const _lastHostedRoomKey = 'lastHostedRoomId';
  static const _matchesPlayedForAdsKey = 'matchesPlayedForAds';
  static const _coinsKey = 'coins';
  static const _unlockedAvatarsKey = 'unlockedAvatarIds';
  static const _cloudAvatarKey = 'cloudAvatarId';
  static const _cloudNameKey = 'cloudDisplayName';
  static const _cloudCoinsKey = 'cloudCoins';
  static const _cloudUnlockedAvatarsKey = 'cloudUnlockedAvatarIds';

  /// Lee las preferencias guardadas (con valores por defecto si es la
  /// primera vez).
  Future<UserPrefs> load() async {
    return UserPrefs(
      avatarId: _box.get(_avatarKey, defaultValue: 'default') as String,
      displayName: _box.get(_nameKey, defaultValue: '') as String,
      soundEnabled: _box.get(_soundKey, defaultValue: true) as bool,
      coins: _box.get(_coinsKey, defaultValue: 0) as int,
      unlockedAvatarIds: _readUnlockedAvatarIds(),
    );
  }

  Future<void> save(UserPrefs prefs) async {
    await _box.put(_avatarKey, prefs.avatarId);
    await _box.put(_nameKey, prefs.displayName);
    await _box.put(_soundKey, prefs.soundEnabled);
    await _box.put(_coinsKey, prefs.coins);
    await _box.put(_unlockedAvatarsKey, prefs.unlockedAvatarIds.toList());
  }

  Set<String> _readUnlockedAvatarIds() {
    final stored = _box.get(_unlockedAvatarsKey) as List?;
    if (stored == null) return const {'default'};
    return {'default', ...stored.cast<String>()};
  }

  Future<void> setAvatarId(String avatarId) => _box.put(_avatarKey, avatarId);

  Future<void> setDisplayName(String displayName) =>
      _box.put(_nameKey, displayName);

  Future<void> setSoundEnabled(bool soundEnabled) =>
      _box.put(_soundKey, soundEnabled);

  /// Última sala que el usuario creó como HOST. Se usa al arrancar la app
  /// para recuperar la sala tras una caída breve de conexión (Camino A).
  Future<String?> readLastHostedRoomId() async =>
      _box.get(_lastHostedRoomKey) as String?;

  Future<void> setLastHostedRoomId(String roomId) async =>
      await _box.put(_lastHostedRoomKey, roomId);

  Future<void> clearLastHostedRoomId() async =>
      await _box.delete(_lastHostedRoomKey);

  /// Contador de partidas terminadas usado para espaciar los intersticiales.
  Future<int> readMatchesPlayedCount() async =>
      _box.get(_matchesPlayedForAdsKey, defaultValue: 0) as int;

  /// Incrementa el contador y devuelve el nuevo valor.
  Future<int> incrementMatchesPlayedCount() async {
    final next = await readMatchesPlayedCount() + 1;
    await _box.put(_matchesPlayedForAdsKey, next);
    return next;
  }

  /// Monedas acumuladas (invitados, sin nube).
  Future<int> readCoins() async =>
      _box.get(_coinsKey, defaultValue: 0) as int;

  Future<void> setCoins(int coins) => _box.put(_coinsKey, coins.clamp(0, 1 << 31));

  /// Suma (o resta, con [delta] negativo) monedas y devuelve el nuevo saldo,
  /// sin bajar de cero.
  Future<int> addCoins(int delta) async {
    final next = (await readCoins() + delta).clamp(0, 1 << 31);
    await _box.put(_coinsKey, next);
    return next;
  }

  /// Desbloquea [avatarId] descontando [price] monedas del saldo local.
  ///
  /// Lanza [AvatarAlreadyOwnedException] si ya estaba desbloqueado o
  /// [InsufficientCoinsException] si el saldo no alcanza; en ambos casos no
  /// modifica nada.
  Future<void> unlockAvatarLocally(String avatarId, int price) async {
    final unlocked = _readUnlockedAvatarIds();
    if (unlocked.contains(avatarId)) {
      throw const AvatarAlreadyOwnedException();
    }
    final coins = await readCoins();
    if (coins < price) {
      throw const InsufficientCoinsException();
    }
    await _box.put(_coinsKey, coins - price);
    await _box.put(_unlockedAvatarsKey, {...unlocked, avatarId}.toList());
  }

  /// Guarda una copia local del último perfil de nube leído con éxito, para
  /// usar como respaldo si una futura lectura de RTDB falla (timeout, sin
  /// red al recién abrir la app) y así no mostrar avatar/monedas por
  /// defecto teniendo datos reales conocidos.
  Future<void> cacheCloudProfile({
    required String avatarId,
    required String displayName,
    required int coins,
    required Set<String> unlockedAvatarIds,
  }) async {
    await _box.put(_cloudAvatarKey, avatarId);
    await _box.put(_cloudNameKey, displayName);
    await _box.put(_cloudCoinsKey, coins);
    await _box.put(_cloudUnlockedAvatarsKey, unlockedAvatarIds.toList());
  }

  /// Lee el último perfil de nube cacheado, o `null` si nunca se guardó
  /// ninguno (primer login de este dispositivo).
  CachedCloudProfile? readCachedCloudProfile() {
    final avatarId = _box.get(_cloudAvatarKey) as String?;
    if (avatarId == null) return null;
    final unlockedRaw = _box.get(_cloudUnlockedAvatarsKey) as List?;
    return CachedCloudProfile(
      avatarId: avatarId,
      displayName: _box.get(_cloudNameKey, defaultValue: '') as String,
      coins: _box.get(_cloudCoinsKey, defaultValue: 0) as int,
      unlockedAvatarIds: {
        'default',
        ...?unlockedRaw?.cast<String>(),
      },
    );
  }
}

/// Última copia local conocida del perfil de nube (avatar, nombre, monedas).
@immutable
class CachedCloudProfile {
  const CachedCloudProfile({
    required this.avatarId,
    required this.displayName,
    required this.coins,
    required this.unlockedAvatarIds,
  });

  final String avatarId;
  final String displayName;
  final int coins;
  final Set<String> unlockedAvatarIds;
}
