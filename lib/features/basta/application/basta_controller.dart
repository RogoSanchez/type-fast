import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/ranking.dart';
import '../../history/application/history_controller.dart';
import '../../history/domain/entities/match_record.dart';
import '../../matchmaking/application/matchmaking_controller.dart';
import '../../matchmaking/application/room_controller.dart';
import '../../matchmaking/domain/entities/game_mode.dart';
import '../../matchmaking/domain/entities/match.dart';
import '../../matchmaking/domain/entities/match_outcome.dart';
import '../../matchmaking/domain/repositories/match_repository.dart';
import '../../offline/application/offline_providers.dart';
import '../../offline/application/offline_room_controller.dart';
import '../../offline/domain/entities/lan_match_session.dart';
import 'basta_scoring.dart';
import 'letter_roulette.dart';

/// Fases de una ronda de Basta (Stop/Tutti Frutti).
///
///  - [letter]: se espera/elige la letra. La lanza el **host** (ruleta) y la
///    persiste en el nodo de la partida; el resto espera al watcher.
///  - [playing]: timer corriendo (reloj único de ronda). **Solo quien complete
///    TODAS sus categorías puede Parar** ([stop]); cualquiera que pare, o la
///    expiración del reloj, escribe `roundPhase='correcting'` en el nodo y
///    todos pasan juntos a [correcting].
///  - [correcting]: todos pueden vetar cuantas palabras quieran (multi-veto).
///    Cada jugador termina su propia corrección ([finishCorrection]) y pasa a
///    [results] SIN esperar al host.
///  - [results]: podio de la ronda (puntos ACUMULADOS + desglose) y espacio
///    para marcar "Listo" ([markReady]); el host avanza de ronda ([nextRound])
///    o cierra la partida ([closeMatch]) cuando todos están listos.
enum BastaPhase { letter, playing, correcting, results }

/// Estado inmutable de la partida de Basta en curso (compendio de rondas).
class BastaState {
  const BastaState({
    this.phase = BastaPhase.letter,
    this.letter = '',
    this.letterSeed = 0,
    this.spinStartAt = 0,
    this.roundStartAt = 0,
    this.categories = const [],
    this.answers = const {},
    this.timeLeft = 0,
    this.duration = 60,
    this.isHost = false,
    this.finished = false,
    this.score,
    this.error,
    this.isPractice = false,
    this.currentRound = 1,
    this.totalRounds = 1,
    this.scores = const {},
    this.winnerId,
    this.corrected = const {},
    this.ready = const {},
  });

  final BastaPhase phase;

  /// Letra de la ronda (mayúscula). Vacía mientras no se haya tirado.
  final String letter;

  /// Semilla de la ruleta compartida: la publica el host ANTES de fijar la
  /// letra para que todos los dispositivos reproduzcan la misma animación.
  /// 0 = aún no se ha tirado.
  final int letterSeed;

  /// Instante (tiempo de SERVIDOR, ms epoch) en el que arranca la animación
  /// de la ruleta en TODOS los dispositivos (lo calcula el host). 0 = aún no
  /// se ha tirado.
  final int spinStartAt;

  /// Instante (tiempo de SERVIDOR, ms epoch) en el que TODOS los
  /// dispositivos arrancan el timer de la ronda. Lo calcula el host
  /// (`serverTime + kRoundStartDelay`) al fijar la letra.
  final int roundStartAt;

  /// Categorías heredadas de la sala (heredadas del [BastaMatch]).
  final List<String> categories;

  /// Respuestas PROPIAS: categoría -> palabra (solo se persisten al parar).
  final Map<String, String> answers;

  /// Segundos restantes de la ronda. Depende de [duration]; en
  /// `correcting`/`results` queda a 0.
  final int timeLeft;

  /// Duración total de la ronda en segundos.
  final int duration;

  /// `true` si este cliente es el host de la partida (dirige la máquina de
  /// rondas: letra, cierre de corrección y paso de ronda).
  final bool isHost;

  /// `true` cuando la PARTIDA completa ha terminado (se agotó la última
  /// ronda), NO cuando terminó una ronda. El fin de UNA ronda es
  /// [phase] == [BastaPhase.results].
  final bool finished;

  /// Puntos de la ronda calculados de forma autoritativa (fin de ronda).
  final BastaScoringResult? score;

  /// Error de la última operación de red (o `null`).
  final String? error;

  /// `true` en una sesión de práctica local (matchId vacío → sin escrituras).
  final bool isPractice;

  /// Ronda actual de la partida (1-based). La avanza el host.
  final int currentRound;

  /// Total de rondas de la partida (heredado de la sala, por defecto 5).
  final int totalRounds;

  /// Puntos ACUMULADOS de cada jugador a través de TODAS las rondas
  /// (`uid → puntos`). Autoritativo: lo escribe el host en el nodo y todos se
  /// sincronizan vía [watchMatch].
  final Map<String, int> scores;

  /// Ganador de la PARTIDA completa (podio final); `null` entre rondas.
  final String? winnerId;

  /// Jugadores que TERMINARON su corrección de la ronda (podio alcanzado sin
  /// esperar al host). Sincronizado desde [BastaMatch.corrected].
  final Set<String> corrected;

  /// Jugadores que marcaron "Listo" en el podio de la ronda. Sincronizado
  /// desde [BastaMatch.ready]; el host solo avanza cuando TODOS los demás
  /// jugadores con respuestas están en [ready].
  final Set<String> ready;

  bool get isPlaying => phase == BastaPhase.playing;
  bool get isCorrecting => phase == BastaPhase.correcting;
  bool get isResults => phase == BastaPhase.results;

  /// `true` cuando se ha escrito una palabra en TODAS las categorías.
  bool get complete =>
      categories.isNotEmpty &&
      categories.every((c) => (answers[c] ?? '').trim().isNotEmpty);

  /// Categorías respondidas con palabra no vacía.
  int get filledCount =>
      answers.values.where((w) => w.trim().isNotEmpty).length;

  /// Puntos ACUMULADOS de cada jugador a través de TODAS las rondas
  /// cerradas. Nunca se limpia durante la partida (alias semántico de
  /// [scores]).
  Map<String, int> get totalScore => scores;

  /// Puntos de la RONDA EN CURSO (aún no plegados en [totalScore]). Se
  /// limpia al iniciar cada ronda nueva (fase `letter`).
  Map<String, int> get roundScore => score?.totalByPlayer ?? const {};

  BastaState copyWith({
    BastaPhase? phase,
    String? letter,
    int? letterSeed,
    int? spinStartAt,
    int? roundStartAt,
    List<String>? categories,
    Map<String, String>? answers,
    int? timeLeft,
    int? duration,
    bool? isHost,
    bool? finished,
    BastaScoringResult? score,
    bool clearScore = false,
    String? error,
    bool? isPractice,
    int? currentRound,
    int? totalRounds,
    Map<String, int>? scores,
    String? winnerId,
    Set<String>? corrected,
    Set<String>? ready,
  }) =>
      BastaState(
        phase: phase ?? this.phase,
        letter: letter ?? this.letter,
        letterSeed: letterSeed ?? this.letterSeed,
        spinStartAt: spinStartAt ?? this.spinStartAt,
        roundStartAt: roundStartAt ?? this.roundStartAt,
        categories: categories ?? this.categories,
        answers: answers ?? this.answers,
        timeLeft: timeLeft ?? this.timeLeft,
        duration: duration ?? this.duration,
        isHost: isHost ?? this.isHost,
        finished: finished ?? this.finished,
        // `roundScore` (via [score]) se limpia al arrancar ronda nueva; el
        // resto de campos sigue el patrón normal de "último gana".
        score: clearScore ? null : (score ?? this.score),
        error: error ?? this.error,
        isPractice: isPractice ?? this.isPractice,
        currentRound: currentRound ?? this.currentRound,
        totalRounds: totalRounds ?? this.totalRounds,
        scores: scores ?? this.scores,
        winnerId: winnerId ?? this.winnerId,
        corrected: corrected ?? this.corrected,
        ready: ready ?? this.ready,
      );
}

/// Controlador de Basta (Stop/Tutti Frutti) como MÁQUINA DE RONDAS dirigida
/// por el host.
///
/// El match NO es una ronda: es el COMPENDIO de TODAS las rondas de la sala
/// ([BastaMatch.totalRounds], por defecto 5). La fase de ronda actual vive en
/// el nodo del match como campos compartidos (`roundPhase`, `currentRound`),
/// de modo que el reloj único se mantiene: quien detiene la ronda escribe
/// `roundPhase='correcting'` y todos avanzan juntos.
///
///  - La letra la decide el host con la ruleta ([setLetterHost]) y se persiste
///    con `setBastaLetter` (escribe letter + roundPhase='playing'); el resto
///    de jugadores avanza cuando el watcher del match la ve llegar.
///  - Las respuestas se acumulan en local ([submitAnswer]) y se persisten al
///    **parar** ([stop]) o cuando expira el timer. Solo quien completó TODAS
///    las categorías puede parar ([complete]); el primero que lo hace (o el
///    reloj que llega a 0) escribe `roundPhase='correcting'`
///    ([MatchRepository.setBastaPhase]); el resto pasa solo a [correcting] al
///    verlo en el stream ([watchMatch]).
///  - En [correcting] se registran vetos multi-palabra ([vetoWord]). Cualquier
///    jugador termina su propia corrección ([finishCorrection]): escribe
///    `corrected/{uid}` en el nodo y pasa a su PODIO ([BastaPhase.results]) SIN
///    esperar al host (el nodo sigue en 'correcting'; cada cliente se
///    auto-sincroniza al ver su propio flag).
///  - El podio es reactivo a la foto del nodo ([_roundScoreFrom]): los puntos
///    de la ronda se recalculan cuando llegan vetos o respuestas tardías.
///  - En el podio cada jugador marca "Listo" ([markReady], `ready/{uid}`).
///    Solo cuando TODOS los demás jugadores con respuestas están listos el
///    host puede avanzar de ronda ([nextRound], persiste `scores` acumulados +
///    `roundPhase='letter'` para la siguiente) o cerrar la última ([closeMatch],
///    [MatchRepository.finishBastaMatch]: ganador + sala cerrada).
///  - La práctica es UNA sola ronda y la cierra su propio [finishCorrection]
///    (podio final).
///
/// Una partida de práctica se indica con un `matchId` vacío en el [BastaMatch]:
/// así todas las escrituras de red quedan inactivas (mismo contrato anti-fuga
/// que `_matchId = null` en sprint/duel).
class BastaController extends StateNotifier<BastaState> {
  BastaController(this._ref) : super(const BastaState());

  final Ref _ref;

  Timer? _ticker;
  String? _matchId;
  bool _isLan = false;
  bool get isLan => _isLan;

  /// Vetos LAN (local por dispositivo): owner -> category -> word -> voters
  final Map<String, Map<String, Map<String, Map<String, bool>>>> _lanVetoes = {};

  /// Última foto del nodo [BastaMatch] (respuestas/vetos de TODOS los
  /// jugadores). La refresca [watchMatch] y se usa como base autoritativa
  /// para el scoring en [finishCorrection].
  BastaMatch? _match;

  /// Reinicia el controlador a un estado limpio (fase [letter], ronda 1),
  /// cancelando el timer y olvidando la partida anterior.
  void reset() {
    _ticker?.cancel();
    _matchId = null;
    _match = null;
    _isLan = false;
    _lanVetoes.clear();
    state = const BastaState();
  }

  /// Inicializa Basta LAN (sin Firebase). Host = dirige ruleta.
  Future<void> startLan(LanMatchSession session, {required bool isHost}) async {
    _ticker?.cancel();
    _matchId = session.matchId;
    _match = null;
    _isLan = true;
    state = BastaState(
      phase: BastaPhase.letter,
      categories: session.categories,
      duration: session.durationSeconds,
      timeLeft: session.durationSeconds,
      isHost: isHost,
      isPractice: false,
      currentRound: 1,
      totalRounds: session.rounds,
      scores: const {},
      letter: '',
      letterSeed: 0,
      spinStartAt: 0,
    );
  }

  /// Aplica veto recibido desde la LAN (remoto) para que el contador
  /// se actualice en el otro dispositivo.
  ///
  /// Idempotente por diseño: fija la pertenencia del votante según
  /// `data['vetoed']` (el resultado exacto que ya calculó el emisor en
  /// [vetoWord]) en vez de alternarla a ciegas. Los mensajes de Basta LAN se
  /// reenvían duplicados (tipo específico + eco `basta_phase`) y el listener
  /// de la pantalla puede volver a disparar este método sobre datos
  /// acumulados de un veto antiguo; con un toggle ciego eso invertía el
  /// estado en cada disparo espurio. Aplicar el mismo payload una o varias
  /// veces debe producir siempre el mismo resultado final.
  void applyLanVeto(Map<String, dynamic> data) {
    if (!_isLan) return;
    final ownerId = data['ownerId'] as String? ?? data['owner'] as String?;
    final category = data['category'] as String?;
    final word = data['word'] as String?;
    final voterId = data['voterId'] as String? ?? data['voter'] as String?;
    final vetoed = data['vetoed'] as bool?;
    if (ownerId == null ||
        category == null ||
        word == null ||
        voterId == null ||
        vetoed == null) {
      return;
    }
    final ownerMap = _lanVetoes.putIfAbsent(ownerId, () => {});
    final catMap = ownerMap.putIfAbsent(category, () => {});
    final wordMap = catMap.putIfAbsent(word, () => {});
    final alreadySet = wordMap.containsKey(voterId);
    if (vetoed == alreadySet) return;
    if (vetoed) {
      wordMap[voterId] = true;
    } else {
      wordMap.remove(voterId);
      if (wordMap.isEmpty) {
        catMap.remove(word);
        if (catMap.isEmpty) ownerMap.remove(category);
        if (ownerMap.isEmpty) _lanVetoes.remove(ownerId);
      }
    }
    state = state.copyWith();
  }

  /// Enruta un mensaje LAN entrante al aplicador que corresponda.
  ///
  /// Todos los mensajes de basta llegan por el mismo canal, así que el tipo se
  /// deduce de su contenido: los de veto traen `ownerId`/`voterId`. Antes esa
  /// inspección del payload se hacía en el `build()` de `BastaScreen`.
  void applyLanMessage(Map<String, dynamic> data) {
    applyLanBastaState(data);
    if (data.containsKey('ownerId') || data.containsKey('voterId')) {
      applyLanVeto(data);
    }
  }

  /// Aplica estado LAN recibido del host (letter/phase/scores/ready/corrected)
  void applyLanBastaState(Map<String, dynamic> data) {
    if (!_isLan) return;
    // El mensaje abre una RONDA NUEVA (fase `letter`): los sets por-ronda que
    // se resetean abajo no deben volver a aplicarse desde `data`, que llega de
    // un merge parcial sobre el snapshot de la ronda anterior y puede arrastrar
    // `ready`/`corrected` rancios (el reset quedaba deshecho unas líneas más
    // abajo y la ronda arrancaba con jugadores ya marcados como "Listo").
    var roundReset = false;
    // Fase ANTES de aplicar el mensaje: más abajo `state.phase` ya se habrá
    // pisado con la fase entrante, y la transición `playing -> correcting`
    // necesita distinguirse de un eco de `correcting` (ver `_finalizePlay`).
    final prevPhase = state.phase;
    final phaseStr = data['phase'] as String? ?? data['roundPhase'] as String?;
    if (phaseStr != null) {
      final p = _phaseFrom(phaseStr);
      // No degradar: si ya estamos en podio (results) no volver a correcting
      if (state.phase == BastaPhase.results && p == BastaPhase.correcting) {
        // solo actualizar scores/winner abajo, no fase
      } else {
        // Para `playing` con `roundStartAt` futuro programamos el arranque;
        // si no hay `roundStartAt` (mensajes antiguos) arrancamos inmediato.
        if (p == BastaPhase.playing && data['letter'] is String) {
          final int roundStartAt = (data['roundStartAt'] as num?)?.toInt() ?? 0;
          state = state.copyWith(
            letter: data['letter'] as String,
            roundStartAt: roundStartAt,
          );
          if (state.timeLeft == 0) state = state.copyWith(timeLeft: state.duration);
          if (roundStartAt > 0) {
            // Mantener en `letter` hasta el instante programado, luego pasar a `playing`
            state = state.copyWith(phase: BastaPhase.letter);
            unawaited(_schedulePlayingAt(roundStartAt));
          } else {
            state = state.copyWith(phase: p);
            _startTicker();
          }
        } else {
          state = state.copyWith(phase: p);
        }
        if (p == BastaPhase.playing && data['letter'] is! String) {
          // `playing` sin letra (compatibilidad) — mantener lógica antigua
          if (state.timeLeft == 0) state = state.copyWith(timeLeft: state.duration);
          _startTicker();
        }
        if (p == BastaPhase.correcting) {
          _ticker?.cancel();
          state = state.copyWith(phase: BastaPhase.correcting, timeLeft: 0);
          // Fin GLOBAL de la ronda: quien NO paró el reloj también tiene que
          // publicar sus respuestas. Sin esto solo llegaban al host las del
          // jugador que pulsó "Parar", así que `answersByPlayer` quedaba
          // incompleto y `scoreRound` daba 0 puntos a los demás (sus palabras
          // se veían en la corrección solo en su propio dispositivo, desde
          // `state.answers`). Equivalente LAN del gate online de `watchMatch`.
          if (prevPhase == BastaPhase.playing) {
            unawaited(_finalizePlay(writeGlobalStop: false));
          }
        }
        if (p == BastaPhase.results) {
          state = state.copyWith(phase: BastaPhase.results, timeLeft: 0);
        }
        if (p == BastaPhase.letter) {
          _ticker?.cancel();
          roundReset = true;
          // Los vetos son por-ronda: si no se limpian aquí, un veto de la
          // ronda anterior puede seguir anulando la misma palabra en una
          // ronda posterior. Todos los dispositivos (host incluido, vía su
          // propio eco) pasan por esta rama al iniciar ronda nueva.
          _lanVetoes.clear();
          state = state.copyWith(
            phase: BastaPhase.letter,
            letter: '',
            answers: const {},
            timeLeft: state.duration,
            letterSeed: data['letterSeed'] as int? ?? 0,
            spinStartAt: data['spinStartAt'] as int? ?? 0,
            // Resetear sets de ronda (same as nextRound)
            corrected: const <String>{},
            ready: const <String>{},
            clearScore: true,
          );
        }
      }
    }
    if (data['letter'] is String && (data['letter'] as String).isNotEmpty) {
      state = state.copyWith(letter: data['letter'] as String);
    }
    if (data['letterSeed'] is int) state = state.copyWith(letterSeed: data['letterSeed'] as int);
    if (data['spinStartAt'] is int) state = state.copyWith(spinStartAt: data['spinStartAt'] as int);
    if (data['scores'] is Map) {
      final scores = <String, int>{};
      (data['scores'] as Map).forEach((k, v) => scores[k.toString()] = (v as num).toInt());
      state = state.copyWith(scores: scores);
    }
    // NOTA: `data['playerScores']` (puntos de la RONDA actual, de
    // `_bastaPlayerScores` en offline_room_controller) NO debe usarse para
    // pisar `state.scores` (el acumulado de rondas ANTERIORES): la UI del
    // podio ya suma `state.scores[uid] + state.score.totalByPlayer[uid]`, así
    // que meter la ronda actual en `scores` duplicaba el puntaje mostrado.
    // `state.scores` solo se actualiza arriba, con `data['scores']`.
    if (data['currentRound'] is int) state = state.copyWith(currentRound: data['currentRound'] as int);
    if (data['winnerId'] is String) state = state.copyWith(winnerId: data['winnerId'] as String);
    if (data['finished'] == true) state = state.copyWith(finished: true);
    if (!roundReset && data['corrected'] is List) {
      final corrected = (data['corrected'] as List).map((e) => e.toString()).toSet();
      state = state.copyWith(corrected: corrected);
    }
    if (!roundReset && data['ready'] is List) {
      final ready = (data['ready'] as List).map((e) => e.toString()).toSet();
      state = state.copyWith(ready: ready);
    }
  }

  /// Inicializa la partida a partir del nodo [BastaMatch].
  ///
  /// Fija la fase según `match.roundPhase`, guarda letra/categorías/duración y
  /// la máquina de rondas ([currentRound], [totalRounds], [scores]).
  /// NO arranca el timer en [BastaPhase.letter]: la letra aún no se ha elegido
  /// (la ruleta lo hará en [setLetterHost]). Si el nodo ya está en 'playing'
  /// (letra girada antes de entrar), el no-host arranca el ticker local.
  void start(BastaMatch match, {required bool isHost}) {
    if (match.isFinished) return;

    _ticker?.cancel();
    _matchId = match.matchId;
    _match = match;

    state = BastaState(
      phase: _phaseFrom(match.roundPhase),
      letter: match.letter,
      letterSeed: match.letterSeed,
      spinStartAt: match.spinStartAt,
      categories: match.categories,
      duration: match.durationSeconds,
      timeLeft: match.durationSeconds,
      isHost: isHost,
      // Práctica local = matchId vacío: sin red, como en sprint/duel.
      isPractice: match.matchId.isEmpty,
      currentRound: match.currentRound,
      totalRounds: match.totalRounds,
      scores: match.scores,
      corrected: match.corrected.keys.toSet(),
      ready: match.ready.keys.toSet(),
    );

    // Ronda en curso ya lanzada (letra en el nodo): el no-host se une al juego.
    if (!isHost && state.phase == BastaPhase.playing && match.letter.isNotEmpty) {
      _startTicker();
    }
  }

  static BastaPhase _phaseFrom(String roundPhase) => switch (roundPhase) {
        'playing' => BastaPhase.playing,
        'correcting' => BastaPhase.correcting,
        'results' => BastaPhase.results,
        _ => BastaPhase.letter,
      };

  /// En LAN la ruleta se tira automáticamente en cada dispositivo (sin depender
  /// del host). Este método fija la letra localmente en ambos roles: si es host
  /// además la difunde para que el resto tenga referencia.
  Future<void> lanSetLetter(String letter) async {
    if (!_isLan) return;
    if (state.phase != BastaPhase.letter) return;
    final normal = letter.trim().toUpperCase();
    if (normal.isEmpty) return;
    state = state.copyWith(letter: normal, phase: BastaPhase.playing);
    _startTicker();
    if (state.isHost) {
      final ctrl = _ref.read(offlineRoomControllerProvider.notifier);
      await ctrl.hostBastaBroadcast('letter', {'letter': normal, 'phase': 'playing'});
    }
  }

  /// El host publica la semilla de la ruleta ([letterSeed]) ANTES de fijar la
  /// letra para que TODOS los dispositivos reproduzcan la MISMA animación y
  /// aterricen en la misma letra (la letra es función determinista de la
  /// semilla, ver [letterFromSeed]).
  ///
  /// También calcula y publica el instante de arranque de la animación en
  /// **tiempo de servidor** ([spinStartAt] = ahora_servidor + margen): cada
  /// dispositivo espera hasta ese instante antes de girar, de modo que todos
  /// arrancan (y aterrizan) a la vez aunque el no-host reciba la semilla más
  /// tarde por la red.
  ///
  /// NO cambia la fase: el nodo sigue en 'letter' hasta que [setLetterHost]
  /// fija la letra y arranca el juego.
  Future<void> spinRoulette(int seed) async {
    if (!state.isHost) return;
    if (state.phase != BastaPhase.letter) return;

    if (_isLan) {
      final startAt = DateTime.now().millisecondsSinceEpoch + kRouletteSpinDelay.inMilliseconds;
      state = state.copyWith(letterSeed: seed, spinStartAt: startAt);
      // Difundir a LAN
      final ctrl = _ref.read(offlineRoomControllerProvider.notifier);
      if (state.isHost) {
        await ctrl.hostBastaBroadcast('letter_seed', {'letterSeed': seed, 'spinStartAt': startAt});
      }
      return;
    }

    final matchId = _matchId;
    // Ancla de arranque en tiempo de servidor (idéntica para todos).
    final now = await _ref.read(matchRepositoryProvider).serverTimeMillis();
    final startAt = now + kRouletteSpinDelay.inMilliseconds;

    if (matchId != null && matchId.isNotEmpty) {
      try {
        await _ref
            .read(matchRepositoryProvider)
            .setBastaLetterSeed(matchId, seed, startAt: startAt);
      } catch (_) {
        state = state.copyWith(error: 'No se pudo sincronizar la ruleta');
        return;
      }
    }
    state = state.copyWith(letterSeed: seed, spinStartAt: startAt);
  }

  /// El host lanza la ruleta: persiste letra + roundPhase='playing' en el nodo
  /// y arranca la fase de juego (timer local).
  ///
  /// Los no-host NO llaman a esto: el watcher del match ([watchMatch]) les
  /// avanza a `playing` cuando la letra llega al nodo.
  Future<void> setLetterHost(String letter) async {
    if (!state.isHost) return;
    if (state.phase != BastaPhase.letter) return;

    final normal = letter.trim().toUpperCase();
    if (normal.isEmpty) return;

    if (_isLan) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final roundStartAt = now + kRoundStartDelay.inMilliseconds;
      state = state.copyWith(letter: normal, roundStartAt: roundStartAt, phase: BastaPhase.playing);
      // Programa el ticker para el instante programado, fase ya en playing para la UI
      final wait = roundStartAt - DateTime.now().millisecondsSinceEpoch;
      if (wait > 0) {
        Future<void>.delayed(Duration(milliseconds: wait), () {
          if (state.phase == BastaPhase.playing && state.letter == normal) {
            if (_ticker == null || !_ticker!.isActive) _startTicker();
          }
        });
      } else {
        _startTicker();
      }
      final ctrl = _ref.read(offlineRoomControllerProvider.notifier);
      await ctrl.hostBastaBroadcast('letter', {
        'letter': normal,
        'phase': 'playing',
        'roundStartAt': roundStartAt,
      });
      return;
    }

    final matchId = _matchId;
    if (matchId != null && matchId.isNotEmpty) {
      try {
        final serverNow = await _ref.read(matchRepositoryProvider).serverTimeMillis();
        final roundStartAt = serverNow + kRoundStartDelay.inMilliseconds;
        await _ref.read(matchRepositoryProvider).setBastaLetter(
              matchId,
              normal,
              roundStartAt: roundStartAt,
            );
        state = state.copyWith(letter: normal, roundStartAt: roundStartAt, phase: BastaPhase.playing);
        final wait = roundStartAt - await _ref.read(matchRepositoryProvider).serverTimeMillis();
        if (wait > 0) {
          // Fase ya en playing para la UI; ticker arranca tras el margen sincronizado
          Future<void>.delayed(Duration(milliseconds: wait), () {
            if (state.phase == BastaPhase.playing && state.letter == normal) {
              if (_ticker == null || !_ticker!.isActive) _startTicker();
            }
          });
        } else {
          _startTicker();
        }
        return;
      } catch (_) {
        state = state.copyWith(error: 'No se pudo guardar la letra');
        return;
      }
    }

    state = state.copyWith(letter: normal);
    _startTicker();
    state = state.copyWith(phase: BastaPhase.playing);
  }

  /// Actualiza localmente la respuesta del jugador en [category].
  ///
  /// NO persiste: las respuestas se escriben al parar ([stop]) o cuando
  /// expira el timer. Una palabra vacía (o solo espacios) limpia la categoría.
  void submitAnswer(String category, String word) {
    if (!state.isPlaying) return;

    final updated = Map<String, String>.of(state.answers);
    if (word.trim().isEmpty) {
      updated.remove(category);
    } else {
      updated[category] = word;
    }
    state = state.copyWith(answers: updated);
  }

  /// **Parar** (fin GLOBAL de la ronda, reloj único): detiene la ronda para
  /// TODOS.
  ///
  /// Solo quien haya completado TODAS las categorías puede parar ([complete]);
  /// si aún faltan categorías no tiene efecto. Al parar: persiste las
  /// respuestas propias no vacías (una escritura por categoría), escribe
  /// `roundPhase='correcting'` en el nodo ([MatchRepository.setBastaPhase]; la
  /// primera escritura gana) y pasa a [correcting], cancelando el timer. Los
  /// demás jugadores se unen automáticamente al ver la fase en [watchMatch].
  Future<void> stop() async {
    if (!state.isPlaying || state.finished) return;
    // Solo quien completó TODAS las categorías puede detener el reloj único.
    if (!state.complete) return;
    await _finalizePlay(writeGlobalStop: true);
  }

  /// Pone o quita un veto del jugador actual ([BastaController.vetoWord]
  /// alterna) sobre la [word] escrita por [ownerId] en [category] durante
  /// [correcting].
  ///
  /// Cualquier jugador puede vetar cuantas palabras quiera, INCLUYENDO las
  /// propias (multi-veto). Si este cliente ya impugna esa palabra, se retira
  /// el veto; si no, se añade. No tiene efecto en práctica (no hay nodo).
  Future<void> vetoWord({
    required String ownerId,
    required String category,
    required String word,
  }) async {
    // Solo tiene sentido durante la corrección de la ronda.
    if (state.phase != BastaPhase.correcting) return;
    if (_isLan) {
      final myDeviceId = _ref.read(deviceIdentityProvider).value?.deviceId ??
          _ref.read(currentUserProvider).value?.id ??
          'lan';
      final ownerMap = _lanVetoes.putIfAbsent(ownerId, () => {});
      final catMap = ownerMap.putIfAbsent(category, () => {});
      final wordMap = catMap.putIfAbsent(word, () => {});
      if (wordMap.containsKey(myDeviceId)) {
        wordMap.remove(myDeviceId);
        if (wordMap.isEmpty) {
          catMap.remove(word);
          if (catMap.isEmpty) ownerMap.remove(category);
          if (ownerMap.isEmpty) _lanVetoes.remove(ownerId);
        }
      } else {
        wordMap[myDeviceId] = true;
      }
      // Difundir para que el otro dispositivo también vea el conteo (opcional)
      try {
        await _ref.read(offlineRoomControllerProvider.notifier).sendBasta(
          'basta_veto',
          {'ownerId': ownerId, 'category': category, 'word': word, 'voterId': myDeviceId, 'vetoed': wordMap.containsKey(myDeviceId)},
        );
        if (state.isHost) {
          await _ref.read(offlineRoomControllerProvider.notifier).hostBastaBroadcast(
            'basta_veto',
            {
              'ownerId': ownerId,
              'category': category,
              'word': word,
              'voterId': myDeviceId,
              'vetoed': wordMap.containsKey(myDeviceId),
            },
          );
        }
      } catch (_) {}
      // Forzar rebuild para refrescar contador vetoed/vetoCount
      state = state.copyWith();
      return;
    }
    final matchId = _matchId;
    final userId = _ref.read(currentUserProvider).value?.id;
    if (matchId == null || matchId.isEmpty || userId == null) return;

    final already = _isVetoed(ownerId, category, word, userId);
    final repo = _ref.read(matchRepositoryProvider);
    if (already) {
      await repo.unvetoWord(
        matchId,
        ownerId: ownerId,
        category: category,
        word: word,
        targetUserId: userId,
      );
    } else {
      await repo.vetoWord(
        matchId,
        ownerId: ownerId,
        category: category,
        word: word,
        targetUserId: userId,
      );
    }
  }

  /// `true` si [voterId] ya impugna la [word] de [ownerId] en [category] en la
  /// foto autoritativa del nodo ([_match]). Igual que la UI, se lee del nodo,
  /// no del estado local: después de una escritura el watcher la refresca.
  bool isVetoed(
    String ownerId,
    String category,
    String word,
    String voterId,
  ) {
    if (_isLan) {
      return _lanVetoes[ownerId]?[category]?[word]?.containsKey(voterId) ?? false;
    }
    return _match?.vetoes[ownerId]?[category]?[word]?.containsKey(voterId) ?? false;
  }

  bool _isVetoed(String o, String c, String w, String v) => isVetoed(o, c, w, v);

  /// Nº de vetos sobre [word] (para contador X/Y en LAN).
  int lanVetoCount(String ownerId, String category, String word) =>
      _lanVetoes[ownerId]?[category]?[word]?.length ?? 0;

  /// Termina la CORRECCIÓN PROPIA: pasa al podio de la ronda sin esperar al
  /// host.
  ///
  /// La llama CUALQUIER jugador (host o no) al terminar de vetar: persiste
  /// `corrected/{uid}` en el nodo ([MatchRepository.setBastaCorrected]), puntúa
  /// la ronda localmente sobre la foto autoritativa del nodo (respuestas y
  /// vetos de TODOS, nunca sobre el estado local) para el podio
  /// ([_roundScoreFrom]) y avanza a [BastaPhase.results].
  ///
  /// Aquí NO se persiste el marcador acumulado: el podio es reactivo a la foto
  /// del nodo, y es el host quien persiste `scores` al avanzar de ronda
  /// ([nextRound]) o cerrar la partida ([closeMatch]). Así ningún jugador
  /// bloquea a los demás mientras correge.
  Future<void> finishCorrection() async {
    if (state.phase != BastaPhase.correcting || state.finished) return;

    final userId = _ref.read(currentUserProvider).value?.id;
    final matchId = _matchId;
    final isPractice = matchId == null || matchId.isEmpty;

    if (_isLan) {
      final myDeviceId = _ref.read(deviceIdentityProvider).value?.deviceId ?? userId ?? 'lan';
      // Intentar usar respuestas compartidas de la sala LAN (si el host ya difundió)
      final offlineBasta = _ref.read(offlineRoomControllerProvider).bastaState;
      Map<String, Map<String, String>> sharedAnswers;
      if (offlineBasta != null && offlineBasta['answersByPlayer'] is Map) {
        final raw = offlineBasta['answersByPlayer'] as Map;
        sharedAnswers = {
          for (final e in raw.entries)
            e.key.toString(): Map<String, String>.from((e.value as Map).map((k, v) => MapEntry(k.toString(), v.toString()))),
        };
        sharedAnswers[myDeviceId] = Map<String, String>.from(state.answers);
      } else {
        sharedAnswers = {myDeviceId: Map<String, String>.from(state.answers)};
      }
      final result = scoreRound(
        answers: sharedAnswers,
        vetoes: _lanVetoes,
        playerCount: sharedAnswers.length,
      );
      final roundPoints = result.totalByPlayer[myDeviceId] ?? result.totalByPlayer[userId ?? 'lan'] ?? 0;
      // `state.scores` NO se toca aquí: representa solo lo acumulado de
      // rondas ANTERIORES (igual que la rama online). La UI del podio suma
      // `state.scores[uid] + state.score.totalByPlayer[uid]` para mostrar el
      // total vigente; si aquí también se plegaran los puntos de esta ronda
      // en `scores`, la ronda actual se contaría dos veces.
      state = state.copyWith(
        phase: BastaPhase.results,
        score: result,
        corrected: {...state.corrected, myDeviceId},
        timeLeft: 0,
      );
      // Notificar al host que terminó corrección, con los puntos de esta ronda
      _ref.read(offlineRoomControllerProvider.notifier).sendBasta('basta_correct', {
        'corrected': true,
        'playerScore': roundPoints,
        'deviceId': myDeviceId,
        'totalScore': (state.scores[myDeviceId] ?? 0) + roundPoints,
      });
      return;
    }

    final result = _roundScoreFrom();

    // Práctica: UNA sola ronda → este paso cierra la partida completa (podio
    // final); sin escrituras de red.
    if (isPractice) {
      state = state.copyWith(
        phase: BastaPhase.results,
        score: result,
        scores: {userId ?? 'local': result.totalByPlayer[userId ?? 'local'] ?? 0},
        winnerId: userId,
        finished: true,
      );
      return;
    }

    // Reporte propio para historial/stats: acumulado (previo + ronda).
    if (userId != null) {
      final repo = _ref.read(matchRepositoryProvider);
      await repo.setBastaCorrected(matchId, userId: userId);
      await repo.updatePlayerState(
        matchId,
        userId: userId,
        snapshot: _roundEndSnapshot(
          score: (state.scores[userId] ?? 0) + (result.totalByPlayer[userId] ?? 0),
        ),
      );
    }

    state = state.copyWith(
      phase: BastaPhase.results,
      score: result,
      corrected: {...state.corrected, ?userId},
      timeLeft: 0,
    );
  }

  /// Marca "Listo" en el podio: este jugador terminó de ver los resultados de
  /// la ronda y está preparado para la siguiente.
  ///
  /// Persiste `ready/{uid}` en el nodo ([MatchRepository.setBastaReady]) e
  /// idempotente: una vez listo no vuelve a escribir. Es el requisito para que
  /// el host pueda avanzar ([nextRound]) o cerrar la partida ([closeMatch]).
  /// No tiene efecto fuera del podio ([BastaPhase.results]).
  Future<void> markReady() async {
    if (state.phase != BastaPhase.results || state.finished) return;
    if (_isLan) {
      final myDeviceId = _ref.read(deviceIdentityProvider).value?.deviceId ??
          _ref.read(currentUserProvider).value?.id ??
          'lan';
      if (state.ready.contains(myDeviceId)) return;
      state = state.copyWith(ready: {...state.ready, myDeviceId});
      _ref.read(offlineRoomControllerProvider.notifier).sendBasta('basta_ready', {'ready': true});
      return;
    }
    final userId = _ref.read(currentUserProvider).value?.id;
    if (userId == null || state.ready.contains(userId)) return;

    final matchId = _matchId;
    if (matchId != null && matchId.isNotEmpty) {
      try {
        await _ref.read(matchRepositoryProvider).setBastaReady(
              matchId,
              userId: userId,
            );
      } catch (_) {
        state = state.copyWith(error: 'No se pudo marcar listo');
        return;
      }
    }
    state = state.copyWith(ready: {...state.ready, userId});
  }

  /// El host arranca la siguiente ronda (ronda intermedia): persiste los
  /// puntos ACUMULADOS de la ronda recién cerrada ([commitBastaScores]) y
  /// resetea el round-local en el nodo ([nextBastaRound]) para que el resto se
  /// sincronice, volviendo a la ruleta ([BastaPhase.letter]).
  ///
  /// Solo el host; y SOLO si TODOS los demás jugadores con respuestas marcaron
  /// "Listo" en el podio ([_othersReady]).
  ///
  /// La ronda objetivo se captura ANTES de los `await` a la red: mientras se
  /// escriben los scores y se avanza el nodo, el propio stream del host ya
  /// notifica el nodo con la ronda nueva (via [watchMatch]), y calcular
  /// `state.currentRound + 1` al final duplicaba el incremento.
  Future<void> nextRound() async {
    if (!state.isHost) return;
    if (state.phase != BastaPhase.results || state.finished) return;
    if (!_othersReady()) return;

    final nextRoundTarget = state.currentRound + 1;
    final accumulated = _isLan ? _accumulatedLan() : _accumulated();
    final matchId = _matchId;
    if (!_isLan && matchId != null && matchId.isNotEmpty) {
      final repo = _ref.read(matchRepositoryProvider);
      await repo.commitBastaScores(matchId, scores: accumulated);
      await repo.nextBastaRound(matchId, currentRound: nextRoundTarget);
    }
    if (_isLan) {
      // `ready`/`corrected` vacíos van EXPLÍCITOS en el payload: tanto el host
      // como el cliente hacen merge parcial sobre el snapshot anterior, así que
      // sin estas claves la lista de "Listos" de la ronda que termina sobrevive
      // al merge y reaparece en la ronda nueva.
      await _ref.read(offlineRoomControllerProvider.notifier).hostBastaBroadcast('basta_next', {'currentRound': nextRoundTarget, 'phase': 'letter', 'scores': accumulated, 'ready': const <String>[], 'corrected': const <String>[]});
    }

    state = state.copyWith(
      currentRound: nextRoundTarget,
      letter: '',
      answers: const {},
      timeLeft: state.duration,
      phase: BastaPhase.letter,
      winnerId: null,
      corrected: const <String>{},
      ready: const <String>{},
      scores: accumulated,
      clearScore: true,
    );
  }

/// El host cierra la PARTIDA completa (última ronda): determina el ganador
  /// sobre el marcador ACUMULADO ([_accumulated]) y cierra el match con
  /// [MatchRepository.finishBastaMatch] (winnerId + sala eliminada).
  ///
  /// Solo el host, en el podio. NO espera a que los demás jugadores marquen
  /// "Listo": la espera ([_othersReady]) solo aplica al avance de ronda
  /// ([nextRound]); cerrar la partida lleva a todos al menú sin esperar a nadie.
  Future<void> closeMatch() async {
    if (!state.isHost) return;
    if (state.phase != BastaPhase.results || state.finished) return;

    final matchId = _matchId;
    final userId = _ref.read(currentUserProvider).value?.id;
    final isPractice = matchId == null || matchId.isEmpty;
    final accumulated = _isLan ? _accumulatedLan() : _accumulated();
    final winner = _pickWinner(accumulated, fallback: userId);

    if (_isLan) {
      await _ref.read(offlineRoomControllerProvider.notifier).hostBastaBroadcast('basta_result', {'winnerId': winner, 'finalScores': accumulated, 'finished': true, 'phase': 'results'});
      state = state.copyWith(phase: BastaPhase.results, scores: accumulated, finished: true, winnerId: winner);
      // También notificar resultado final LAN general (`gameResult` /
      // `status: finished`): lo consume el reporte de estado de la sala del
      // host (ver `offlineRoomControllerProvider`); Basta NO navega a
      // `LanResultScreen` con esto (su podio final es `RoundResultScreen`,
      // que ya acumula las rondas).
      final ctrl = _ref.read(offlineRoomControllerProvider.notifier);
      final winnerName = winner == null
          ? null
          : _ref.read(offlineRoomControllerProvider).room?.players
                  .where((p) => p.deviceId == winner)
                  .map((p) => p.displayName)
                  .firstOrNull ??
              winner;
      // En empate (`winner == null`), todos los que comparten el puntaje
      // máximo son "ganadores" a efectos de mostrarlos y premiarlos.
      final winnerIds = winner != null
          ? [winner]
          : accumulated.isEmpty
              ? const <String>[]
              : (() {
                  final maxScore =
                      accumulated.values.reduce((a, b) => a > b ? a : b);
                  return accumulated.entries
                      .where((e) => e.value == maxScore)
                      .map((e) => e.key)
                      .toList();
                })();
      await ctrl.hostBastaBroadcast('result', {
        'winnerId': winner,
        'winnerIds': winnerIds,
        'winnerName': winnerName,
        'finalScores': accumulated,
        'mode': 'basta',
        'reason': 'basta_finished',
        'serverTimestamp': DateTime.now().millisecondsSinceEpoch,
      });
      return;
    }

    if (!isPractice) {
      await _ref.read(matchRepositoryProvider).finishBastaMatch(
            matchId,
            roomId: _roomIdToClose(),
            winnerId: winner,
            finalScores: accumulated,
          );
    }

    state = state.copyWith(
      phase: BastaPhase.results,
      scores: accumulated,
      finished: true,
      winnerId: winner,
    );

    if (userId != null) {
      final outcome = winner == null
          ? MatchOutcome.draw
          : (winner == userId ? MatchOutcome.win : MatchOutcome.loss);
      await _ref.read(historyRepositoryProvider).add(
            MatchRecord(
              matchId: matchId ?? 'practice',
              mode: GameMode.basta,
              outcome: outcome,
              score: accumulated[userId] ?? 0,
              wpm: 0,
              accuracy: 0,
              playedAt: DateTime.now().millisecondsSinceEpoch,
            ),
          );
      // El historial se cachea en `historyControllerProvider`: sin este
      // invalidate, Historial y Estadísticas no se enteran de la partida
      // recién guardada hasta el próximo reinicio.
      _ref.invalidate(historyControllerProvider);
    }
  }

  /// Puntos de la RONDA actual sobre la foto autoritativa del nodo
  /// (respuestas y vetos de TODOS), con [scoreRound]. En práctica (sin nodo)
  /// puntúa solo lo propio del estado local.
  BastaScoringResult _roundScoreFrom() {
    final match = _match;
    final userId = _ref.read(currentUserProvider).value?.id;
    final isPractice = _matchId == null || _matchId!.isEmpty;
    return scoreRound(
      answers: isPractice
          ? {userId ?? 'local': state.answers}
          : match?.answers ?? const {},
      // Los vetos van en el nodo como `vetoes/{owner}/{category}/{word}/{voter}`.
      // `BastaMatch.vetoes` ya expone el mapa de 4 niveles (owner → categoría →
      // palabra → votante), que es el que espera `scoreRound`.
      vetoes: isPractice
          ? const <String, Map<String, Map<String, Map<String, bool>>>>{}
          : match?.vetoes ??
              const <String, Map<String, Map<String, Map<String, bool>>>>{},
      playerCount: isPractice ? 1 : (match?.players.length ?? 1),
    );
  }

  /// Puntos ACUMULADOS por jugador (compendio de rondas): los ya persistidos
  /// ([BastaState.scores], rondas anteriores) + los de la ronda actual sobre
  /// la foto autoritativa del nodo. Lo usa el host para persistir `scores` al
  /// avanzar de ronda ([nextRound]) o para el marcador final ([closeMatch]).
  Map<String, int> _accumulated() {
    final result = _roundScoreFrom();
    final match = _match;
    final userId = _ref.read(currentUserProvider).value?.id;
    final isPractice = _matchId == null || _matchId!.isEmpty;
    final uids = isPractice
        ? <String>{userId ?? 'local'}
        : <String>{
            ...?match?.players.keys,
            ...?match?.answers.keys,
          };
    return <String, int>{
      for (final uid in uids)
        uid: (state.scores[uid] ?? 0) + (result.totalByPlayer[uid] ?? 0),
    };
  }

  /// Equivalente LAN de [_accumulated]: sin nodo online (`_match`) del que
  /// leer jugadores/respuestas, se usan los ids ya presentes en
  /// `state.score.totalByPlayer` (la ronda que cada cliente calculó
  /// localmente sobre las respuestas compartidas de TODOS, ver
  /// [finishCorrection]) para sumarlos sobre lo acumulado de rondas
  /// anteriores.
  Map<String, int> _accumulatedLan() {
    final roundTotals = state.score?.totalByPlayer ?? const <String, int>{};
    return <String, int>{
      for (final uid in roundTotals.keys)
        uid: (state.scores[uid] ?? 0) + (roundTotals[uid] ?? 0),
    };
  }

  /// `true` cuando TODOS los demás jugadores de la partida han marcado "Listo"
  /// en el podio ([BastaState.ready]). Requisito para que el host avance de
  /// ronda ([nextRound]) o cierre la partida ([closeMatch]). Sin nodo
  /// (práctica) o sin otros jugadores, pasa (no hay a quién esperar).
  ///
  /// IMPORTANTE: se espera a TODOS los jugadores de `match.players`, NO a los
  /// que tengan respuestas visibles en el nodo (`match.answers`). El host puede
  /// terminar la corrección antes de que las respuestas de los demás se
  /// propaguen (fin de la ronda disparado por quien completa todo); filtrar
  /// por respuestas dejaba a esos jugadores (aún sin respuestas en el nodo)
  /// fuera de la espera, y el host podía avanzar sin esperar su "Listo".
  bool _othersReady() {
    if (_isLan) {
      final myDeviceId = _ref.read(deviceIdentityProvider).value?.deviceId ??
          _ref.read(currentUserProvider).value?.id;
      final room = _ref.read(offlineRoomControllerProvider).room;
      if (room == null) return true;
      final others = room.players.map((p) => p.deviceId).where((u) => u != myDeviceId).toSet();
      if (others.isEmpty) return true;
      return others.every(state.ready.contains);
    }
    final match = _match;
    final userId = _ref.read(currentUserProvider).value?.id;
    if (match == null || userId == null) return true;
    final others = match.players.keys.where((u) => u != userId).toSet();
    if (others.isEmpty) return true;
    return others.every(state.ready.contains);
  }

  /// Ganador de la partida: máximo de [accumulated]. Si el primer puesto
  /// queda empatado tras comparar a todos los jugadores, no hay ganador
  /// único: devuelve `null` (empate).
  String? _pickWinner(Map<String, int> accumulated, {String? fallback}) {
    if (accumulated.isEmpty) return fallback;
    final rank = rankWithTiebreak<MapEntry<String, int>>(
      accumulated.entries.toList(),
      (a, b) => b.value.compareTo(a.value),
    );
    return rank.isDraw ? null : rank.ranked.first.key;
  }

  /// Observa el nodo de la partida.
  ///
  /// Refresca la foto autoritativa del [BastaMatch] (`_match`) y sincroniza la
  /// máquina de rondas:
  ///  - local [playing] → node 'correcting': el reloj único paró (lo detuvo
  ///    quien completó, o expiró): persiste lo propio y pasa a [correcting]
  ///    SIN escribir la fase (no sobrescribe el flag).
  ///  - local [letter] → node 'playing' con letra: el host la giró: arranca el
  ///    timer local y pasa a [playing].
  ///  - local [correcting] con su `corrected` en el nodo: terminó su
  ///    corrección (la escribió él o el watcher la trajo): pasa al podio
  ///    [results] SIN esperar al host y re-puntúa la ronda por si llegan vetos
  ///    tardíos.
  ///  - node 'letter' (ronda recién iniciada por el host): reinicia el
  ///    round-local para la nueva ronda (también a los rezagados que nunca
  ///    corrigieron).
  ///  - node 'results' (solo lo escribe el host al cerrar la partida con
  ///    [finishBastaMatch]): sincroniza marcador/ganador y marca `finished`.
  void watchMatch(Match? match) {
    if (match is! BastaMatch) return;

    _match = match;

    // Precalienta el offset servidor-reloj local (no-op tras la primera vez):
    // así `serverTimeMillis` es instantánea cuando llegue el instante de
    // arranque de la ruleta y el no-host no se queda esperando a la red.
    unawaited(_ref.read(matchRepositoryProvider).prewarmServerTime());

    final nodePhase = match.roundPhase;
    final localPhase = state.phase;
    final userId = _ref.read(currentUserProvider).value?.id;

    // Sincroniza los flags por-jugador (corrección terminada y Listo) y la
    // semilla/instante de arranque compartidos de la ruleta (el resto de
    // dispositivos la anima a la misma hora de servidor).
    state = state.copyWith(
      corrected: match.corrected.keys.toSet(),
      ready: match.ready.keys.toSet(),
      letterSeed: match.letterSeed,
      spinStartAt: match.spinStartAt,
    );

    // Fin GLOBAL de la ronda: quien esté jugando se une a la corrección solo.
    if (localPhase == BastaPhase.playing && nodePhase == 'correcting') {
      unawaited(_finalizePlay(writeGlobalStop: false));
      return;
    }

    // El host avanza localmente en setLetterHost; aquí avanza el resto cuando
    // la letra elegida llega al nodo. Fase pasa a `playing` inmediato para
    // la UI, pero el ticker arranca sincronizado en `roundStartAt`.
    if (localPhase == BastaPhase.letter &&
        nodePhase == 'playing' &&
        match.letter.isNotEmpty) {
      state = state.copyWith(
        letter: match.letter,
        roundStartAt: match.roundStartAt,
        phase: BastaPhase.playing,
      );
      if (match.roundStartAt > 0) {
        _ticker?.cancel();
        unawaited(_scheduleTickerAt(match.roundStartAt));
      } else {
        _startTicker();
      }
      return;
    }

    // Corrección terminada por este jugador → podio, sin esperar al host.
    if (localPhase == BastaPhase.correcting && userId != null) {
      if (match.corrected.containsKey(userId)) {
        // Primera frame del podio: ya con marcador acumulado y puntos de la
        // ronda (la rama de podio vivo los refresca en eventos posteriores).
        state = state.copyWith(
          phase: BastaPhase.results,
          timeLeft: 0,
          scores: match.scores,
          currentRound: match.currentRound,
          totalRounds: match.totalRounds,
          winnerId: match.winnerId,
          score: _roundScoreFrom(),
        );
        return;
      }
      // Aún corrigiendo: refrescar el marcador acumulado de la máquina.
      state = state.copyWith(
        scores: match.scores,
        currentRound: match.currentRound,
        totalRounds: match.totalRounds,
        winnerId: match.winnerId,
      );
      return;
    }

    // El host arrancó una ronda nueva: reinicia el round-local. Viene ANTES
    // del podio vivo para que un cliente en results (o un rezagado que nunca
    // corrigió) no se quede anclado en la ronda anterior.
    //
    // IMPORTANTE: la semilla/instante de arranque se CONSERVAN del nodo
    // (`match.letterSeed`/`match.spinStartAt`): el host publica la semilla SIN
    // cambiar la fase (sigue en 'letter' hasta que fija la letra), así que si
    // el nodo ya trae semilla esta rama no debe borrarla (si no, el no-host
    // nunca la vería y la ruleta no giraría). Solo vuelven a 0 cuando el nodo
    // las reinicia (`nextBastaRound` → `letterSeed: 0`).
    if (nodePhase == 'letter') {
      if (localPhase == BastaPhase.letter) {
        // Arranque o re-sync: adoptar la máquina de rondas del nodo.
        state = state.copyWith(
          letter: '',
          letterSeed: match.letterSeed,
          spinStartAt: match.spinStartAt,
          answers: const {},
          timeLeft: state.duration,
          currentRound: match.currentRound,
          totalRounds: match.totalRounds,
          clearScore: true,
        );
      } else {
        state = state.copyWith(
          phase: BastaPhase.letter,
          letter: '',
          letterSeed: match.letterSeed,
          spinStartAt: match.spinStartAt,
          answers: const {},
          timeLeft: state.duration,
          currentRound: match.currentRound,
          totalRounds: match.totalRounds,
          winnerId: null,
          corrected: const <String>{},
          ready: const <String>{},
          clearScore: true,
        );
      }
      return;
    }

    // Podio resultante de la propia corrección: podio vivo, re-puntúa por si
    // llegan vetos/respuestas tardías de otros jugadores. NO captura el evento
    // final (node 'results'), que lo maneja la rama de abajo.
    if (localPhase == BastaPhase.results && !state.finished && nodePhase != 'results') {
      state = state.copyWith(
        scores: match.scores,
        currentRound: match.currentRound,
        totalRounds: match.totalRounds,
        winnerId: match.winnerId,
        score: _roundScoreFrom(),
      );
      return;
    }

    // Podio FINAL: el host cerró la partida (node 'results' + status finished).
    if (nodePhase == 'results') {
      state = state.copyWith(
        scores: match.scores,
        currentRound: match.currentRound,
        totalRounds: match.totalRounds,
        winnerId: match.winnerId,
        finished: match.isFinished ? true : state.finished,
      );
      if (localPhase != BastaPhase.results) {
        state = state.copyWith(phase: BastaPhase.results, timeLeft: 0);
      }
      return;
    }

    // 'playing' ya adoptado: solo refrescar el marcador acumulado.
    if (localPhase == BastaPhase.playing) {
      state = state.copyWith(
        scores: match.scores,
        currentRound: match.currentRound,
        totalRounds: match.totalRounds,
        winnerId: match.winnerId,
      );
    }
  }

  /// Cuenta de [BastaState.duration] a 0 (Timer.periodic de 1s); al llegar a
  /// 0 la ronda se cierra sola (equivalente a [stop]: se persisten las
  /// respuestas propias y se escribe `roundPhase='correcting'`), SIN
  /// comprobar [BastaState.complete] (el reloj expira solo).
  void _onTick() {
    if (state.phase != BastaPhase.playing || state.finished) return;

    final timeLeft = state.timeLeft - 1;
    if (timeLeft <= 0) {
      state = state.copyWith(timeLeft: 0);
      unawaited(_finalizePlay(writeGlobalStop: true));
    } else {
      state = state.copyWith(timeLeft: timeLeft);
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  /// Programa solo el ticker para `roundStartAt` (fase ya en `playing`).
  Future<void> _scheduleTickerAt(int roundStartAt) async {
    final int wait;
    if (_isLan) {
      wait = roundStartAt - DateTime.now().millisecondsSinceEpoch;
    } else {
      final serverNow = await _ref.read(matchRepositoryProvider).serverTimeMillis();
      wait = roundStartAt - serverNow;
    }
    if (wait > 0) {
      await Future<void>.delayed(Duration(milliseconds: wait));
      if (state.phase != BastaPhase.playing) return;
    }
    if (_ticker == null || !_ticker!.isActive) _startTicker();
  }

  /// Programa el paso a `playing` y el arranque del ticker para el instante
  /// futuro `roundStartAt` (tiempo de servidor). Ambos dispositivos usan
  /// `serverTimeMillis()` corregido por el offset, por lo que arrancan en el
  /// mismo instante absoluto con un pequeño retraso perceptible idéntico.
  Future<void> _schedulePlayingAt(int roundStartAt) async {
    if (roundStartAt == 0) {
      if (state.phase != BastaPhase.playing) {
        state = state.copyWith(phase: BastaPhase.playing);
      }
      _startTicker();
      return;
    }
    final int wait;
    if (_isLan) {
      wait = roundStartAt - DateTime.now().millisecondsSinceEpoch;
    } else {
      final serverNow = await _ref.read(matchRepositoryProvider).serverTimeMillis();
      wait = roundStartAt - serverNow;
    }
    if (wait > 0) {
      await Future<void>.delayed(Duration(milliseconds: wait));
      if (state.phase == BastaPhase.playing) return; // ya arrancó por otro camino
    }
    if (state.phase != BastaPhase.playing) {
      state = state.copyWith(phase: BastaPhase.playing);
    }
    _startTicker();
  }

  /// Persiste las respuestas propias no vacías, (opcionalmente) marca el fin
  /// GLOBAL de la ronda y pasa a [correcting]. Compartido por [stop] y la
  /// expiración del timer ([_onTick], `writeGlobalStop: true`) y por la
  /// auto-transición cuando otro jugador detuvo el reloj ([watchMatch],
  /// `writeGlobalStop: false`).
  Future<void> _finalizePlay({required bool writeGlobalStop}) async {
    _ticker?.cancel();

    if (_isLan) {
      final answers = Map<String, String>.from(state.answers);
      if (state.isHost) {
        await _ref.read(offlineRoomControllerProvider.notifier).hostRememberBastaAnswers(answers);
      } else {
        await _ref.read(offlineRoomControllerProvider.notifier).sendBasta('basta_stop', {'answers': answers, 'phase': 'correcting'});
      }
      if (writeGlobalStop && !state.isHost) {
        // ya enviado arriba
      } else if (writeGlobalStop && state.isHost) {
        // host ya difundió via hostRememberBastaAnswers
      }
      state = state.copyWith(phase: BastaPhase.correcting, timeLeft: 0);
      return;
    }

    final matchId = _matchId;
    final userId = _ref.read(currentUserProvider).value?.id;
    try {
      if (matchId != null && matchId.isNotEmpty && userId != null) {
        final repo = _ref.read(matchRepositoryProvider);
        for (final MapEntry(:key, :value) in state.answers.entries) {
          if (value.trim().isEmpty) continue;
          await repo.submitAnswer(
            matchId,
            userId: userId,
            category: key,
            word: value,
          );
        }
        // Fin GLOBAL: solo quien pare (o el reloj que expira) escribe la fase;
        // quien se une por el watcher no debe sobrescribirla.
        if (writeGlobalStop) {
          await repo.setBastaPhase(matchId, 'correcting');
        }
        // Señalar el fin de ronda: el estado del jugador marca `finished` para
        // que la pantalla sepa cuándo TODOS han parado.
        await repo.updatePlayerState(
          matchId,
          userId: userId,
          snapshot: _roundEndSnapshot(),
        );
      }
    } catch (_) {
      state = state.copyWith(error: 'No se pudieron guardar las respuestas');
    }

    state = state.copyWith(phase: BastaPhase.correcting, timeLeft: 0);
  }

  /// Snapshot de fin de ronda para el estado del jugador. [score] es el total
  /// ACUMULADO del jugador cuando lo aporta [finishCorrection]; por defecto se
  /// usa el número de categorías respondidas (fin de juego del reloj).
  MatchSnapshot _roundEndSnapshot({int? score}) {
    final filled = state.answers.values.where((w) => w.trim().isNotEmpty).length;
    return MatchSnapshot(
      displayName: _ref.read(currentUserProvider).value?.displayName ?? '',
      progress: state.categories.isEmpty
          ? (filled > 0 ? 1.0 : 0.0)
          : filled / state.categories.length,
      currentIndex: filled,
      errors: 0,
      wpm: 0,
      finished: true,
      finishTimestamp: DateTime.now().millisecondsSinceEpoch,
      score: score ?? filled,
    );
  }

  /// Id de la sala a cerrar al terminar la partida (mismo acoplamiento que
  /// sprint/duel: flujo legacy de matchmaking o sala persistente del lobby).
  String? _roomIdToClose() =>
      _ref.read(matchmakingControllerProvider).roomId ??
      _ref.read(roomControllerProvider).room?.id;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

final bastaControllerProvider = StateNotifierProvider<BastaController, BastaState>(
  (ref) => BastaController(ref),
);