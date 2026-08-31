import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/entities/room.dart';
import 'room_controller.dart';

/// Resultado de intentar recuperar la sala pausada del host.
enum RoomRecoveryOutcome {
  /// La sala se restauró a `lobby` y el `RoomController` quedó listo para
  /// las acciones del lobby (abandonar / iniciar partida).
  recovered,

  /// La ventana de gracia venció (o la sala ya no sirve por otro motivo): se
  /// purgó y se olvidó su id.
  gone,
}

/// Recuperación de la sala que el host dejó en `paused` tras una caída breve
/// de conexión (Camino A).
///
/// Antes `home_screen` llamaba a `roomRepositoryProvider` y a
/// `userPrefsRepositoryProvider` directamente desde el widget
/// (`recoverHostRoom`, `watchRoom().first.timeout`, `deleteHostRoom`,
/// `clearLastHostedRoomId`). La detección de la sala recuperable sigue
/// viviendo en `recoverMyRoomProvider` (`core/providers.dart`): aquí solo van
/// las DOS acciones que el usuario puede tomar sobre ella.
class RoomRecoveryController {
  RoomRecoveryController(this._ref);

  final Ref _ref;

  /// El host acepta recuperar [room]: la restaura a `lobby` (si sigue dentro
  /// de la ventana de gracia) y deja el `RoomController` listo para el lobby.
  Future<RoomRecoveryOutcome> recover(Room room) async {
    final repo = _ref.read(roomRepositoryProvider);
    try {
      await repo.recoverHostRoom(room.id);
      final restored = await repo
          .watchRoom(room.id)
          .first
          .timeout(const Duration(seconds: 5));
      if (restored == null || restored.status != 'lobby') {
        // La ventana de gracia venció mientras el usuario decidía.
        await _forget();
        return RoomRecoveryOutcome.gone;
      }
      // El roomId guardado NO se limpia: la sala sigue siendo recuperable si
      // el host vuelve a caer antes de iniciar la partida.
      _ref.read(roomControllerProvider.notifier).enterRecoveredRoom(restored);
      _ref.invalidate(recoverMyRoomProvider);
      return RoomRecoveryOutcome.recovered;
    } catch (_) {
      return RoomRecoveryOutcome.gone;
    }
  }

  /// El host rechaza la recuperación (o no respondió a tiempo): la sala se
  /// purga en el servidor y se olvida su id para no volver a preguntar.
  Future<void> discard(Room room) async {
    try {
      await _ref.read(roomRepositoryProvider).deleteHostRoom(room.id);
    } catch (_) {
      // Best-effort: si no hay red, `cleanupStaleRooms` la purgará igual.
    }
    await _forget();
  }

  Future<void> _forget() async {
    await _ref.read(userPrefsRepositoryProvider).clearLastHostedRoomId();
    _ref.invalidate(recoverMyRoomProvider);
  }
}

final roomRecoveryControllerProvider = Provider<RoomRecoveryController>(
  (ref) => RoomRecoveryController(ref),
);
