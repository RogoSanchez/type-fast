import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../data/device_identity_repository.dart';
import '../domain/entities/device_identity.dart';

/// Nombre personalizado que el jugador elige en la pantalla de entrada offline.
/// Persiste durante la sesión. Si null/vacío, usa [DeviceIdentity.displayName].
final lanDisplayNameProvider = StateProvider<String>((ref) => '');

/// Acceso al almacén de identidad local.
final deviceIdentityRepositoryProvider =
    Provider<DeviceIdentityRepository>((ref) => DeviceIdentityRepository());

/// Identidad efectiva para las salas LAN (Plan A + C).
///
/// La identidad dentro de una sala local es SIEMPRE la local (`DeviceIdentity`):
/// no depende de sesión. Pero si hay una sesión Firebase activa, el
/// nombre/avatar se "heredan" del perfil online para que el jugador se vea
/// igual en ambos modos. El `deviceId` nunca cambia.
///
/// El modo offline no exige login: con sesión `null` se usa el perfil guardado
/// en Hive tal cual.
final deviceIdentityProvider = FutureProvider<DeviceIdentity>((ref) async {
  final repo = ref.watch(deviceIdentityRepositoryProvider);
  final user = ref.watch(currentUserProvider).value;
  final base = await repo.load();

  if (user == null) return base;
  return DeviceIdentity(
    deviceId: base.deviceId,
    displayName: user.displayName.isEmpty ? base.displayName : user.displayName,
    avatarId: user.avatarId.isEmpty ? base.avatarId : user.avatarId,
  );
});

/// Edita el perfil local (nombre/avatar) que se muestra en salas LAN. El id de
/// dispositivo no cambia. No toca el perfil online ni Firebase.
final offlineProfileControllerProvider =
    StateNotifierProvider<OfflineProfileController, DeviceIdentity?>((ref) {
  return OfflineProfileController(ref);
});

class OfflineProfileController extends StateNotifier<DeviceIdentity?> {
  OfflineProfileController(this._ref) : super(null);

  final Ref _ref;
  Timer? _nameDebounce;

  Future<void> update({String? displayName, String? avatarId}) async {
    final current = await _ref.read(deviceIdentityProvider.future);
    final repo = _ref.read(deviceIdentityRepositoryProvider);
    final next = current.copyWith(displayName: displayName, avatarId: avatarId);
    await repo.save(next);
    _ref.invalidate(deviceIdentityProvider);
    state = next;
  }

  /// Persiste [displayName] en Hive 500 ms después de la última pulsación.
  ///
  /// La pantalla de entrada offline escribía en disco en **cada tecla** del
  /// campo de nombre (`onChanged`); el nombre que de verdad usa la sala LAN al
  /// crear/unirse sale de `lanDisplayNameProvider` (en memoria, sin debounce),
  /// así que retrasar la escritura persistente es seguro: solo afecta a qué
  /// nombre se precarga la próxima vez que se abra la app.
  void updateDisplayNameDebounced(String displayName) {
    _nameDebounce?.cancel();
    if (displayName.isEmpty) return;
    _nameDebounce = Timer(
      const Duration(milliseconds: 500),
      () => update(displayName: displayName),
    );
  }

  @override
  void dispose() {
    _nameDebounce?.cancel();
    super.dispose();
  }
}