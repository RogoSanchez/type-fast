import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ads/ad_config.dart';
import '../providers.dart';

/// Lógica del sistema de monedas: cómo se ganan y dónde se persisten.
///
/// Las pantallas no deciden nada de esto: solo piden "premiá al ganador" o
/// "mostrá el anuncio" y renderizan el resultado.
class CoinsController {
  CoinsController(this._ref);

  final Ref _ref;

  /// Premia al jugador local por ganar una partida real.
  Future<void> awardWin() => _award(AdConfig.kWinCoins);

  /// Premia al jugador local solo si está entre los ganadores de la partida.
  ///
  /// [winnerIds] tiene un solo id con ganador único, o varios en un empate
  /// (todos los empatados cobran). [localId] es el uid en online o el
  /// `deviceId` en LAN (donde puede haber invitados sin cuenta). Si
  /// [winnerIds] está vacío o [localId] es nulo, no se premia a nadie.
  Future<void> awardWinIfInWinnerSet({
    required Set<String> winnerIds,
    required String? localId,
  }) async {
    if (localId == null || !winnerIds.contains(localId)) return;
    await awardWin();
  }

  /// Muestra el anuncio recompensado y, si el usuario lo completa, le otorga
  /// [AdConfig.kRewardedAdCoins]. Devuelve `true` si se ganaron las monedas.
  Future<bool> watchAdForCoins() async {
    final earned = await _ref.read(rewardedAdControllerProvider).show();
    if (earned) await _award(AdConfig.kRewardedAdCoins);
    return earned;
  }

  /// Suma monedas y refresca el saldo: a la nube con cuenta conectada
  /// (`users/{uid}/coins`), a Hive para invitados.
  ///
  /// Best-effort: ganar una partida LAN sin internet no debe romper la
  /// pantalla de resultado por no poder escribir en Firebase.
  Future<void> _award(int amount) async {
    final user = _ref.read(currentUserProvider).value;
    final isConnected = user != null && !user.isGuest;

    try {
      if (isConnected) {
        await _ref.read(authRepositoryProvider).addCoins(amount);
        _ref.invalidate(currentUserProvider);
      } else {
        await _ref.read(userPrefsRepositoryProvider).addCoins(amount);
        _ref.invalidate(userPrefsProvider);
      }
    } catch (_) {
      // Sin red o sin permisos: no se otorgan, pero la pantalla sigue viva.
    }
  }
}
