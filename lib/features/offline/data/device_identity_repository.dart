import 'dart:math';

import 'package:hive/hive.dart';

import '../domain/entities/device_identity.dart';

/// Persistencia de la identidad local del dispositivo en Hive.
///
/// Almacena una única identidad por instalación bajo la clave `identity`.
/// [load] devuelve la identidad existente o genera una nueva con el id de
/// dispositivo (hex aleatorio criptográfico) usando los [fallbackName] y
/// [fallbackAvatar] solo la primera vez.
class DeviceIdentityRepository {
  DeviceIdentityRepository({Box? box}) : _box = box ?? Hive.box('deviceIdentity');

  static const _identityKey = 'identity';

  final Box _box;

  /// Carga la identidad persistida o crea la primera (deviceId nuevo + datos
  /// por defecto). Los fallbacks solo aplican en la primera instalación.
  Future<DeviceIdentity> load({
    String fallbackName = 'Jugador',
    String fallbackAvatar = 'default',
  }) async {
    final raw = _box.get(_identityKey);
    if (raw is Map) {
      final identity = DeviceIdentity.fromJson(Map<String, dynamic>.from(raw));
      // Asegurar que siempre haya un deviceId válido persistido.
      if (identity.hasValidId) return identity;
    }
    final identity = DeviceIdentity(
      deviceId: _generateDeviceId(),
      displayName: fallbackName,
      avatarId: fallbackAvatar,
    );
    await save(identity);
    return identity;
  }

  Future<void> save(DeviceIdentity identity) =>
      _box.put(_identityKey, identity.toJson());

  /// Actualiza solo el perfil visible (nombre/avatar) sin tocar el id.
  Future<void> setProfile({String? displayName, String? avatarId}) async {
    final current = await load();
    await save(current.copyWith(displayName: displayName, avatarId: avatarId));
  }

  /// 128 bits aleatorios seguros como hex: id estable de instalación.
  static String _generateDeviceId() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}