import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../offline/application/offline_room_controller.dart';
import 'basta_controller.dart';
import 'letter_roulette.dart';

/// Etapa del giro de la ruleta desde el punto de vista de ESTE dispositivo.
enum SpinStatus {
  /// Nada que hacer: aún no se tiró, o la letra ya quedó fijada.
  idle,

  /// Ya se conoce la semilla y se espera el instante compartido de arranque.
  waitingToStart,

  /// La pantalla debe estar reproduciendo la animación.
  animating,
}

@immutable
class BastaSpinState {
  const BastaSpinState({
    this.status = SpinStatus.idle,
    this.seed = 0,
  });

  final SpinStatus status;

  /// Semilla del giro en curso (propia o recibida por la red). Determina la
  /// rotación final y la letra de aterrizaje.
  final int seed;

  bool get isSpinning => status != SpinStatus.idle;

  BastaSpinState copyWith({SpinStatus? status, int? seed}) => BastaSpinState(
        status: status ?? this.status,
        seed: seed ?? this.seed,
      );
}

/// Orquesta el protocolo de giro de la ruleta de Basta.
///
/// La animación es **compartida y determinista**: la letra es función pura de
/// la semilla ([letterFromSeed]), así que todos los dispositivos que reciben
/// la misma semilla aterrizan en la misma letra. Para que además arranquen a
/// la vez, el host publica un `spinStartAt` en hora de servidor y cada
/// dispositivo espera hasta ese instante.
///
/// Toda esa secuencia —decidir quién puede girar, generar y publicar la
/// semilla, esperar el instante compartido y fijar la letra al terminar—
/// vivía dentro del `State` de la pantalla, con `Future.delayed` y
/// `addPostFrameCallback` mutando campos **durante el `build()`**. Aquí queda
/// fuera del widget, que solo reproduce la animación cuando el estado se pone
/// en [SpinStatus.animating] y avisa al terminar con [onAnimationFinished].
class BastaSpinController extends StateNotifier<BastaSpinState> {
  BastaSpinController(this._ref) : super(const BastaSpinState()) {
    _sub = _ref.listen<BastaState>(
      bastaControllerProvider,
      (_, next) => _sync(next),
    );
    _sync(_ref.read(bastaControllerProvider));
  }

  final Ref _ref;
  ProviderSubscription<BastaState>? _sub;

  /// Semilla que este dispositivo ya animó: evita repetir la animación remota
  /// cada vez que el watcher refresca el estado.
  int _playedSeed = 0;

  /// Un giro propio ya se disparó en esta ronda (evita auto-tirar dos veces).
  bool _selfSpinRequested = false;

  bool get _isLan =>
      _ref.read(offlineRoomControllerProvider).matchSession != null;

  /// Reacciona a cada cambio del estado de basta: auto-tira al entrar a la
  /// fase de letra, reproduce el giro remoto cuando llega la semilla del host
  /// y rearma todo al empezar una ronda nueva.
  void _sync(BastaState basta) {
    if (!mounted) return;

    // Ronda nueva: la semilla se reinició, todo vuelve a estar listo.
    if (basta.letterSeed == 0 && basta.phase == BastaPhase.letter) {
      if (_playedSeed != 0) _playedSeed = 0;
    }
    if (basta.phase != BastaPhase.letter && _selfSpinRequested) {
      _selfSpinRequested = false;
    }

    if (state.isSpinning) return;

    // Auto-giro: la ruleta se tira sola al entrar, sin depender de un botón.
    // En LAN gira cada dispositivo (semilla local); en online solo el host la
    // genera y el resto la reproduce.
    final canSelfSpin = _isLan || basta.isHost;
    if (canSelfSpin &&
        basta.letterSeed == 0 &&
        basta.phase == BastaPhase.letter &&
        !_selfSpinRequested) {
      _selfSpinRequested = true;
      unawaited(requestSpin());
      return;
    }

    // No-host: la semilla y el instante de arranque llegaron por la red.
    if (!basta.isHost &&
        basta.letterSeed > 0 &&
        basta.spinStartAt > 0 &&
        basta.letterSeed != _playedSeed) {
      _playedSeed = basta.letterSeed;
      unawaited(_playRemote(basta.letterSeed, basta.spinStartAt));
    }
  }

  /// Genera una semilla, la publica y arranca la animación en el instante
  /// compartido. En online solo el host puede hacerlo.
  Future<void> requestSpin() async {
    final basta = _ref.read(bastaControllerProvider);
    if (basta.phase != BastaPhase.letter || state.isSpinning) return;
    if (!_isLan && !basta.isHost) return;

    final result = LetterRoulette().spin();
    _playedSeed = result.seed;
    state = BastaSpinState(status: SpinStatus.waitingToStart, seed: result.seed);

    await _ref.read(bastaControllerProvider.notifier).spinRoulette(result.seed);
    if (!mounted) return;

    await _waitUntilStart(_ref.read(bastaControllerProvider).spinStartAt);
    if (!mounted) return;

    state = state.copyWith(status: SpinStatus.animating);
  }

  /// Reproduce el giro que publicó el host, arrancando en el mismo instante.
  Future<void> _playRemote(int seed, int startAt) async {
    state = BastaSpinState(status: SpinStatus.waitingToStart, seed: seed);
    await _waitUntilStart(startAt);
    if (!mounted) return;
    state = state.copyWith(status: SpinStatus.animating);
  }

  /// La pantalla terminó de animar: se fija la letra de la ronda.
  ///
  /// La letra no se transporta: se deriva de la semilla, que ya es compartida.
  Future<void> onAnimationFinished() async {
    if (state.status != SpinStatus.animating) return;
    final seed = state.seed;
    state = state.copyWith(status: SpinStatus.idle);
    if (seed <= 0) return;

    final letter = letterFromSeed(seed);
    final notifier = _ref.read(bastaControllerProvider.notifier);

    if (_isLan) {
      // En LAN ambos roles fijan la letra localmente; el host además difunde.
      await notifier.lanSetLetter(letter);
      return;
    }
    // En online la fija el host; a los no-host los avanza el watcher del nodo.
    if (_ref.read(bastaControllerProvider).isHost) {
      await notifier.setLetterHost(letter);
    }
  }

  /// Espera hasta [targetMs], medido en hora de SERVIDOR, para que todos los
  /// dispositivos arranquen a la vez aunque reciban la semilla en momentos
  /// distintos. En LAN no hay Firebase: se usa el reloj local (el host difunde
  /// `startAt` en ms epoch, mismo reloj aproximado).
  Future<void> _waitUntilStart(int targetMs) async {
    if (targetMs <= 0) return;

    final int now;
    if (_isLan) {
      now = DateTime.now().millisecondsSinceEpoch;
    } else {
      now = await _ref.read(matchRepositoryProvider).serverTimeMillis();
      if (!mounted) return;
    }

    final delay = targetMs - now;
    if (delay > 0) {
      await Future<void>.delayed(Duration(milliseconds: delay));
    }
  }

  @override
  void dispose() {
    _sub?.close();
    super.dispose();
  }
}

/// `autoDispose`: cada entrada a la ruleta arranca con el giro rearmado.
final bastaSpinControllerProvider =
    StateNotifierProvider.autoDispose<BastaSpinController, BastaSpinState>(
  (ref) => BastaSpinController(ref),
);
