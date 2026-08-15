import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Preferencias locales del perfil. Funcionan también para invitados,
/// que no tienen backend asociado.
@immutable
class UserPrefs {
  const UserPrefs({
    this.avatarId = 'default',
    this.displayName = '',
    this.soundEnabled = true,
  });

  /// Ícono seleccionado (id de un asset/IconData predefinido).
  final String avatarId;

  /// Nombre mostrado en el perfil local.
  final String displayName;

  /// Sonido de la app activado/desactivado.
  final bool soundEnabled;

  UserPrefs copyWith({
    String? avatarId,
    String? displayName,
    bool? soundEnabled,
  }) {
    return UserPrefs(
      avatarId: avatarId ?? this.avatarId,
      displayName: displayName ?? this.displayName,
      soundEnabled: soundEnabled ?? this.soundEnabled,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is UserPrefs &&
            other.avatarId == avatarId &&
            other.displayName == displayName &&
            other.soundEnabled == soundEnabled;
  }

  @override
  int get hashCode => Object.hash(avatarId, displayName, soundEnabled);
}

/// Persistencia de preferencias locales del perfil en Hive.
class UserPrefsRepository {
  UserPrefsRepository({Box? box}) : _box = box ?? Hive.box('userPrefs');

  final Box _box;

  static const _avatarKey = 'avatarId';
  static const _nameKey = 'displayName';
  static const _soundKey = 'soundEnabled';

  /// Lee las preferencias guardadas (con valores por defecto si es la
  /// primera vez).
  Future<UserPrefs> load() async {
    return UserPrefs(
      avatarId: _box.get(_avatarKey, defaultValue: 'default') as String,
      displayName: _box.get(_nameKey, defaultValue: '') as String,
      soundEnabled: _box.get(_soundKey, defaultValue: true) as bool,
    );
  }

  Future<void> save(UserPrefs prefs) async {
    await _box.put(_avatarKey, prefs.avatarId);
    await _box.put(_nameKey, prefs.displayName);
    await _box.put(_soundKey, prefs.soundEnabled);
  }

  Future<void> setAvatarId(String avatarId) => _box.put(_avatarKey, avatarId);

  Future<void> setDisplayName(String displayName) =>
      _box.put(_nameKey, displayName);

  Future<void> setSoundEnabled(bool soundEnabled) =>
      _box.put(_soundKey, soundEnabled);
}
