import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import 'basta_controller.dart';

/// Segundos restantes hasta el instante compartido de arranque de la ronda.
///
/// Emite mientras la letra ya está fijada y se espera `roundStartAt`, para la
/// cuenta atrás "3-2-1" bajo la ruleta.
///
/// Usa la hora de SERVIDOR corregida ([MatchRepository.correctedNowMillis],
/// cacheada y síncrona) y nunca el reloj crudo del dispositivo: así el número
/// coincide en todos los dispositivos aunque sus relojes estén desfasados, y
/// es el mismo instante que decide el cambio de pantalla en `BastaScreen`.
///
/// Antes esto era un `Timer.periodic` dentro del `State` de la pantalla que
/// forzaba un `setState` vacío cada 200 ms.
final bastaCountdownProvider = StreamProvider.autoDispose<int>((ref) async* {
  // Solo se re-suscribe si cambia la fase o el instante de arranque, no en
  // cada cambio del estado de basta.
  final phase = ref.watch(bastaControllerProvider.select((s) => s.phase));
  final roundStartAt =
      ref.watch(bastaControllerProvider.select((s) => s.roundStartAt));

  if (phase != BastaPhase.playing || roundStartAt <= 0) return;

  final repo = ref.read(matchRepositoryProvider);

  while (true) {
    final remainingMs = roundStartAt - repo.correctedNowMillis();
    yield math.max(1, (remainingMs / 1000).ceil());
    if (remainingMs <= 0) return;
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
});
