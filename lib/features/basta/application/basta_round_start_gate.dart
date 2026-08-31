import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import 'basta_controller.dart';

/// ¿Llegó ya el instante compartido de arranque de la ronda?
///
/// Decide cuándo la pantalla puede pasar de la ruleta al juego. Sin este gate
/// el host cambiaba de pantalla al instante (su propia escritura local)
/// mientras el resto esperaba la propagación de Firebase: el host "arrancaba"
/// antes. Esperando a `roundStartAt` —el mismo ancla de tiempo de SERVIDOR que
/// usa el controlador para arrancar el ticker— todos cambian a la vez.
///
/// Empieza en `true`: en práctica y en LAN `roundStartAt` se queda en 0 y no
/// hay nada que esperar. Solo se cierra cuando llega un ancla real (> 0).
///
/// El instante **nunca** se resuelve con una comprobación síncrona (ni con el
/// reloj del dispositivo ni con un offset de servidor que podría no estar
/// cacheado todavía: ambos harían que un dispositivo llegara antes que otro).
/// Se asume en espera y se resuelve pidiendo la hora de servidor de verdad.
class BastaRoundStartGate extends StateNotifier<bool> {
  BastaRoundStartGate(this._ref) : super(true) {
    _sub = _ref.listen<int>(
      bastaControllerProvider.select((s) => s.roundStartAt),
      (_, next) => _onTargetChanged(next),
      fireImmediately: true,
    );
  }

  final Ref _ref;
  ProviderSubscription<int>? _sub;
  Timer? _poll;
  int _target = 0;

  void _onTargetChanged(int roundStartAt) {
    if (roundStartAt == _target) return;
    _target = roundStartAt;

    if (roundStartAt <= 0) {
      _stopPoll();
      state = true;
      return;
    }

    state = false;
    unawaited(_check());
    _poll ??= Timer.periodic(
      const Duration(milliseconds: 150),
      (_) => unawaited(_check()),
    );
  }

  Future<void> _check() async {
    if (!mounted) return;
    final target = _target;
    if (target <= 0) {
      _reached();
      return;
    }
    final now = await _ref.read(matchRepositoryProvider).serverTimeMillis();
    if (!mounted) return;
    if (now >= target) _reached();
  }

  void _reached() {
    _stopPoll();
    if (mounted && !state) state = true;
  }

  void _stopPoll() {
    _poll?.cancel();
    _poll = null;
  }

  @override
  void dispose() {
    _stopPoll();
    _sub?.close();
    super.dispose();
  }
}

final bastaRoundStartGateProvider =
    StateNotifierProvider.autoDispose<BastaRoundStartGate, bool>(
  (ref) => BastaRoundStartGate(ref),
);
