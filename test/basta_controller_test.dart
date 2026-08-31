import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/auth/domain/entities/user_profile.dart';
import 'package:type_fast/features/basta/application/basta_controller.dart';
import 'package:type_fast/features/matchmaking/application/matchmaking_controller.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match_outcome.dart';
import 'package:type_fast/features/matchmaking/domain/entities/player_state.dart';
import 'package:type_fast/features/matchmaking/domain/repositories/match_repository.dart';
import 'package:type_fast/features/offline/application/offline_room_controller.dart';
import 'package:type_fast/features/offline/domain/entities/lan_match_session.dart';

import 'helpers/fakes.dart';

/// Espía del canal LAN: sustituye al [OfflineRoomController] real (que sin host
/// ni cliente conectado descartaría los envíos en silencio) para comprobar QUÉ
/// publica el controlador de Basta al terminar la fase de juego.
class RecordingOfflineRoom extends OfflineRoomController {
  RecordingOfflineRoom() : super(_NullRef());

  final List<Map<String, String>> rememberedAnswers = [];
  final List<({String type, Map<String, dynamic> data})> sent = [];

  @override
  Future<void> hostRememberBastaAnswers(Map<String, String> answers) async {
    rememberedAnswers.add(Map<String, String>.from(answers));
  }

  @override
  Future<void> sendBasta(String type, Map<String, dynamic> data) async {
    sent.add((type: type, data: Map<String, dynamic>.from(data)));
  }
}

/// El [Ref] solo lo usa el controlador real (identidad del dispositivo, red);
/// el espía sobrescribe todo lo que lo tocaría, así que nunca se invoca.
class _NullRef implements Ref {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('RecordingOfflineRoom no usa el Ref');
}

/// Extiende el [FakeMatchRepository] compartido grabando SOLO las llamadas
/// específicas de basta (letra, fases, respuestas, vetos, scores y cierre de
/// partida); el resto del comportamiento (updatePlayerState…) lo hereda.
class RecordingBastaRepo extends FakeMatchRepository {
  final List<String> setBastaLetterCalls = [];
  final List<({String matchId, String roundPhase})> setBastaPhaseCalls = [];
  final List<({String userId, String category, String word})>
      submitAnswerCalls = [];
  final List<
      ({
        String ownerId,
        String category,
        String word,
        String targetUserId
      })> vetoWordCalls = [];
  final List<
      ({
        String ownerId,
        String category,
        String word,
        String targetUserId
      })> unvetoWordCalls = [];
  final List<({String matchId, Map<String, int> scores})>
      commitBastaScoresCalls = [];
  final List<({String matchId, int currentRound})> nextBastaRoundCalls = [];
  final List<({String matchId, String userId})> setBastaCorrectedCalls = [];
  final List<({String matchId, String userId})> setBastaReadyCalls = [];
  final List<
      ({
        String matchId,
        String? roomId,
        String? winnerId,
        Map<String, int> finalScores
      })> finishBastaMatchCalls = [];

  /// Hook opcional para inyectar una notificación del nodo a mitad del avance
  /// de ronda (reproduce la carrera del salto de ronda del host).
  void Function()? onNextBastaRound;

  @override
  Future<void> setBastaLetter(String matchId, String letter, {required int roundStartAt}) async {
    setBastaLetterCalls.add(letter);
    lastMatchId = matchId;
  }

  @override
  Future<void> setBastaPhase(String matchId, String roundPhase) async {
    setBastaPhaseCalls.add((matchId: matchId, roundPhase: roundPhase));
    lastMatchId = matchId;
  }

  @override
  Future<void> submitAnswer(
    String matchId, {
    required String userId,
    required String category,
    required String word,
  }) async {
    submitAnswerCalls.add((userId: userId, category: category, word: word));
    lastMatchId = matchId;
  }

  @override
  Future<void> vetoWord(
    String matchId, {
    required String ownerId,
    required String category,
    required String word,
    required String targetUserId,
  }) async {
    vetoWordCalls.add((
      ownerId: ownerId,
      category: category,
      word: word,
      targetUserId: targetUserId,
    ));
  }

  @override
  Future<void> unvetoWord(
    String matchId, {
    required String ownerId,
    required String category,
    required String word,
    required String targetUserId,
  }) async {
    unvetoWordCalls.add((
      ownerId: ownerId,
      category: category,
      word: word,
      targetUserId: targetUserId,
    ));
  }

  @override
  Future<void> commitBastaScores(
    String matchId, {
    required Map<String, int> scores,
  }) async {
    commitBastaScoresCalls.add((matchId: matchId, scores: scores));
    lastMatchId = matchId;
  }

  @override
  Future<void> nextBastaRound(
    String matchId, {
    required int currentRound,
  }) async {
    nextBastaRoundCalls.add((matchId: matchId, currentRound: currentRound));
    lastMatchId = matchId;
    // Permite inyectar, a mitad del avance de ronda, la notificación del nodo
    // ya avanzado (como haría el stream en producción) para reproducir la
    // carrera del salto de ronda del host.
    onNextBastaRound?.call();
  }

  @override
  Future<void> setBastaCorrected(
    String matchId, {
    required String userId,
  }) async {
    setBastaCorrectedCalls.add((matchId: matchId, userId: userId));
    lastMatchId = matchId;
  }

  @override
  Future<void> setBastaReady(
    String matchId, {
    required String userId,
  }) async {
    setBastaReadyCalls.add((matchId: matchId, userId: userId));
    lastMatchId = matchId;
  }

  @override
  Future<void> finishBastaMatch(
    String matchId, {
    String? roomId,
    required String? winnerId,
    required Map<String, int> finalScores,
  }) async {
    finishBastaMatchCalls.add((
      matchId: matchId,
      roomId: roomId,
      winnerId: winnerId,
      finalScores: finalScores,
    ));
    lastMatchId = matchId;
  }
}

/// MatchmakingController con una sala en curso (`roomId`) para verificar que
/// `finishBastaMatch` borra la sala al acabar la partida.
class _PrefilledMatchmaking extends MatchmakingController {
  // Los parámetros del padre son privados de su librería: no se pueden usar
  // super-parámetros desde aquí, solo reenvío posicional.
  // ignore: use_super_parameters
  _PrefilledMatchmaking(MatchRepository repo, Ref ref) : super(repo, ref) {
    state = state.copyWith(roomId: 'room-final');
  }
}

/// Match de basta por defecto: 3 rondas, ronda 1, fase 'letter', scores vacíos.
BastaMatch makeBastaMatch({
  String matchId = 'match-test',
  int duration = 60,
  List<String> categories = const ['animales', 'cosas', 'nombres'],
  int totalRounds = 3,
  int currentRound = 1,
  String roundPhase = 'letter',
  String letter = '',
  Map<String, int> scores = const {},
  Map<String, bool> corrected = const {},
  Map<String, bool> ready = const {},
}) {
  return Match.basta(
    matchId: matchId,
    mode: GameMode.basta,
    status: 'playing',
    durationSeconds: duration,
    players: const {
      'u1': PlayerState(displayName: 'Ana'),
      'guest1': PlayerState(displayName: 'Rival'),
    },
    categories: categories,
    totalRounds: totalRounds,
    currentRound: currentRound,
    roundPhase: roundPhase,
    letter: letter,
    scores: scores,
    corrected: corrected,
    ready: ready,
  ) as BastaMatch;
}

/// Host: arranca la ronda (setLetterHost) y completa TODAS las categorías.
void _hostPlayAndComplete(BastaController ctrl, FakeAsync async) {
  ctrl.start(makeBastaMatch(totalRounds: 3), isHost: true);
  ctrl.setLetterHost('s');
  async.flushMicrotasks();
  ctrl.submitAnswer('animales', 'perro');
  ctrl.submitAnswer('cosas', 'silla');
  ctrl.submitAnswer('nombres', 'pablo');
  expect(ctrl.state.complete, isTrue);
}

/// No-host: avanza a playing al ver la letra del host y completa sus
/// categorías. Devuelve el match con las respuestas de TODOS ya en el nodo.
BastaMatch _rivalAnswersBastaMatch() => makeBastaMatch().copyWith(
      answers: const {
        'u1': {'animales': 'perro', 'cosas': 'silla', 'nombres': 'pablo'},
        'guest1': {'animales': 'gato', 'cosas': 'casa', 'nombres': 'pepe'},
      },
    );

void main() {
  test('start inicializa la máquina de rondas desde el nodo en fase letter '
      'sin timer', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(duration: 45), isHost: true);

      expect(ctrl.state.phase, BastaPhase.letter);
      expect(ctrl.state.letter, '');
      expect(ctrl.state.categories, ['animales', 'cosas', 'nombres']);
      expect(ctrl.state.duration, 45);
      expect(ctrl.state.timeLeft, 45);
      expect(ctrl.state.isHost, isTrue);
      expect(ctrl.state.finished, isFalse);
      expect(ctrl.state.isPractice, isFalse);
      // Máquina de rondas: 3 rondas, en la 1ª, sin puntos acumulados.
      expect(ctrl.state.currentRound, 1);
      expect(ctrl.state.totalRounds, 3);
      expect(ctrl.state.scores, isEmpty);

      // La letra aún no se ha tirado: el timer NO arranca.
      async.elapse(const Duration(seconds: 5));
      expect(ctrl.state.phase, BastaPhase.letter);
      expect(ctrl.state.timeLeft, 45);

      container.dispose();
    });
  });

  test('setLetterHost persiste letra + fase playing y pasa a jugar', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(duration: 30), isHost: true);

      var done = false;
      ctrl.setLetterHost('m').then((_) => done = true);
      async.flushMicrotasks();

      expect(done, isTrue);
      expect(fake.setBastaLetterCalls, ['M']);
      expect(fake.lastMatchId, 'match-test');
      expect(ctrl.state.phase, BastaPhase.playing);
      expect(ctrl.state.isPlaying, isTrue);
      expect(ctrl.state.letter, 'M');
      expect(ctrl.state.timeLeft, 30);

      // El ticking descuenta desde duration (con margen sincronizado 3000ms:
      // el ticker arranca a los 3s y de ahí tiquea cada segundo).
      async.elapse(const Duration(seconds: 5));
      expect(ctrl.state.timeLeft, 28);

      container.dispose();
    });
  });

  test('setLetterHost se ignora para el no-host; su watcher avanza a playing',
      () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(duration: 30), isHost: false);
      expect(ctrl.state.isHost, isFalse);

      ctrl.setLetterHost('m');
      async.flushMicrotasks();
      // El no-host no puede fijar la letra ni arrancar la ronda por su cuenta.
      expect(ctrl.state.phase, BastaPhase.letter);
      expect(ctrl.state.letter, '');
      expect(fake.setBastaLetterCalls, isEmpty);

      // El watcher del match trae la letra cuando el host la persiste
      // (el nodo pasa a 'playing').
      ctrl.watchMatch(
        makeBastaMatch(duration: 30)
            .copyWith(letter: 'M', roundPhase: 'playing'),
      );
      expect(ctrl.state.phase, BastaPhase.playing);
      expect(ctrl.state.letter, 'M');

      async.elapse(const Duration(seconds: 2));
      expect(ctrl.state.timeLeft, 28);

      container.dispose();
    });
  });

  test('submitAnswer actualiza las respuestas propias sin persistir', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(), isHost: true);
      ctrl.setLetterHost('a'); // → playing
      async.flushMicrotasks();

      ctrl.submitAnswer('animales', 'perro');
      ctrl.submitAnswer('cosas', '   '); // palabra vacía: se limpia
      expect(ctrl.state.answers, {'animales': 'perro'});
      expect(ctrl.state.complete, isFalse);
      expect(ctrl.state.filledCount, 1);

      // Nada llega al repo todavía.
      expect(fake.submitAnswerCalls, isEmpty);

      container.dispose();
    });
  });

  test('stop escribe la fase compartida correcting y persiste las '
      'respuestas antes de corregir', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      _hostPlayAndComplete(ctrl, async);

      var stopped = false;
      ctrl.stop().then((_) => stopped = true);
      async.flushMicrotasks();
      expect(stopped, isTrue);

      // Solo las categorías con palabra llegan al repo (una escritura c/u).
      expect(fake.submitAnswerCalls, [
        (userId: 'u1', category: 'animales', word: 'perro'),
        (userId: 'u1', category: 'cosas', word: 'silla'),
        (userId: 'u1', category: 'nombres', word: 'pablo'),
      ]);
      // Fin GLOBAL de la ronda: fase 'correcting' en el nodo compartido.
      expect(fake.setBastaPhaseCalls, [
        (matchId: 'match-test', roundPhase: 'correcting'),
      ]);
      // Fin de ronda señalado en el estado del jugador.
      expect(fake.lastUpdate?.finished, isTrue);
      expect(fake.lastUpdate?.score, 3);

      expect(ctrl.state.phase, BastaPhase.correcting);
      expect(ctrl.state.isCorrecting, isTrue);

      // El ticker quedó cancelado: el tiempo ya no descuenta.
      async.elapse(const Duration(seconds: 4));
      expect(ctrl.state.phase, BastaPhase.correcting);
      expect(ctrl.state.timeLeft, 0);

      container.dispose();
    });
  });

  test('stop se ignora si aún faltan categorías por completar', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(), isHost: true);
      ctrl.setLetterHost('s');
      async.flushMicrotasks();

      ctrl.submitAnswer('animales', 'perro'); // faltan 'cosas' y 'nombres'
      expect(ctrl.state.complete, isFalse);

      ctrl.stop();
      async.flushMicrotasks();

      // Sigue en juego: no persiste ni escribe la fase de corrección.
      expect(ctrl.state.phase, BastaPhase.playing);
      expect(ctrl.state.isPlaying, isTrue);
      expect(fake.submitAnswerCalls, isEmpty);
      expect(fake.setBastaPhaseCalls, isEmpty);
      expect(fake.lastUpdate, isNull);

      container.dispose();
    });
  });

  test('parar dos veces es idempotente (no duplica escrituras)', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      _hostPlayAndComplete(ctrl, async);

      var stopped = false;
      ctrl.stop().then((_) => stopped = true);
      async.flushMicrotasks();
      expect(stopped, isTrue);

      var stoppedAgain = false;
      ctrl.stop().then((_) => stoppedAgain = true);
      async.flushMicrotasks();
      expect(stoppedAgain, isTrue);

      // Ya en correcting: el segundo stop no duplica escrituras.
      expect(fake.submitAnswerCalls, hasLength(3));
      expect(fake.setBastaPhaseCalls, hasLength(1));

      container.dispose();
    });
  });

  test('watchMatch pasa solo a correcting si otro detuvo la ronda '
      '(roundPhase=correcting), sin escribir la fase', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(), isHost: false);
      // Avanza a playing al ver la letra del host.
      ctrl.watchMatch(
        makeBastaMatch().copyWith(letter: 'M', roundPhase: 'playing'),
      );
      expect(ctrl.state.phase, BastaPhase.playing);

      ctrl.submitAnswer('animales', 'perro');
      ctrl.submitAnswer('cosas', 'silla');

      // El watcher trae el fin GLOBAL de la ronda (lo escribió otro jugador).
      ctrl.watchMatch(
        makeBastaMatch().copyWith(
          roundPhase: 'correcting',
          answers: const {
            'u1': {'animales': 'perro', 'cosas': 'silla'},
          },
        ),
      );
      async.flushMicrotasks();

      // Auto-transición a corrección, persistiendo lo propio (2 categorías).
      expect(ctrl.state.phase, BastaPhase.correcting);
      expect(fake.submitAnswerCalls, hasLength(2));
      expect(fake.lastUpdate?.finished, isTrue);
      // NO vuelve a escribir la fase: ya la marcó quien paró.
      expect(fake.setBastaPhaseCalls, isEmpty);

      container.dispose();
    });
  });

  test('el timer descuenta y al llegar a 0 pasa a correcting sin esperar '
      'a completar', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(duration: 3), isHost: true);
      ctrl.setLetterHost('t');
      async.flushMicrotasks();
      ctrl.submitAnswer('animales', 'perro'); // solo 1 de 3 → no completa
      expect(ctrl.state.timeLeft, 3);

      // El ticker no arranca hasta el margen sincronizado (3000ms): los 3
      // primeros elapses de 1s no descuentan nada todavía.
      async.elapse(const Duration(seconds: 1));
      expect(ctrl.state.timeLeft, 3);
      async.elapse(const Duration(seconds: 1));
      expect(ctrl.state.timeLeft, 3);
      async.elapse(const Duration(seconds: 1));
      expect(ctrl.state.timeLeft, 3);
      async.elapse(const Duration(seconds: 1));
      expect(ctrl.state.timeLeft, 2);
      async.elapse(const Duration(seconds: 1));
      expect(ctrl.state.timeLeft, 1);
      async.elapse(const Duration(seconds: 1));
      async.flushMicrotasks();

      expect(ctrl.state.phase, BastaPhase.correcting);
      expect(ctrl.state.timeLeft, 0);

      // El fin de ronda también se señala al expirar el tiempo; la respuesta
      // parcial sí se persiste (el reloj expira solo, sin exigir `complete`).
      expect(fake.submitAnswerCalls, [
        (userId: 'u1', category: 'animales', word: 'perro'),
      ]);
      expect(fake.setBastaPhaseCalls, [
        (matchId: 'match-test', roundPhase: 'correcting'),
      ]);
      expect(fake.lastUpdate?.finished, isTrue);

      container.dispose();
    });
  });

  test('vetoWord solo actúa en fase correcting', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(), isHost: true);
      ctrl.setLetterHost('a');
      async.flushMicrotasks();
      ctrl.submitAnswer('animales', 'perro');
      ctrl.submitAnswer('cosas', 'silla');
      ctrl.submitAnswer('nombres', 'pablo');

      // Jugando: el veto no tiene efecto.
      ctrl.vetoWord(ownerId: 'guest1', category: 'animales', word: 'perro');
      async.flushMicrotasks();
      expect(fake.vetoWordCalls, isEmpty);

      // Al parar (correcting) el veto sí se registra.
      var stopped = false;
      ctrl.stop().then((_) => stopped = true);
      async.flushMicrotasks();
      expect(stopped, isTrue);
      expect(ctrl.state.phase, BastaPhase.correcting);

      ctrl.vetoWord(ownerId: 'guest1', category: 'animales', word: 'perro');
      async.flushMicrotasks();
      expect(fake.vetoWordCalls, [
        (
          ownerId: 'guest1',
          category: 'animales',
          word: 'perro',
          targetUserId: 'u1',
        ),
      ]);

      container.dispose();
    });
  });

  test('vetoWord alterna: añade si no voté y retira si ya voté', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(), isHost: false);
      // El no-host juega la ronda: ve la letra del host y el reloj que para.
      ctrl.watchMatch(
        makeBastaMatch().copyWith(letter: 'M', roundPhase: 'playing'),
      );
      expect(ctrl.state.phase, BastaPhase.playing);
      ctrl.submitAnswer('animales', 'perro');
      // El watcher trae el fin GLOBAL (lo escribió otro jugador): ya corrige.
      ctrl.watchMatch(
        makeBastaMatch().copyWith(
          roundPhase: 'correcting',
          answers: const {
            'guest1': {'animales': 'perro'},
          },
        ),
      );
      async.flushMicrotasks();
      expect(ctrl.state.phase, BastaPhase.correcting);

      // 1) Aún no voto → se añade el veto del uid propio.
      ctrl.vetoWord(ownerId: 'guest1', category: 'animales', word: 'perro');
      async.flushMicrotasks();
      expect(fake.vetoWordCalls.length, 1);
      expect(fake.unvetoWordCalls, isEmpty);

      // 2) El watcher trae al nodo el veto ya persistido (así lo pintó la UI).
      ctrl.watchMatch(
        makeBastaMatch().copyWith(
          roundPhase: 'correcting',
          answers: const {
            'guest1': {'animales': 'perro'},
          },
          vetoes: const {
            'guest1': {
              'animales': {'perro': {'u1': true}},
            },
          },
        ),
      );

      // 3) Segunda pulsación sobre la misma palabra → se retira el veto.
      ctrl.vetoWord(ownerId: 'guest1', category: 'animales', word: 'perro');
      async.flushMicrotasks();
      expect(fake.vetoWordCalls.length, 1); // no vuelve a añadir
      expect(fake.unvetoWordCalls, [
        (
          ownerId: 'guest1',
          category: 'animales',
          word: 'perro',
          targetUserId: 'u1',
        ),
      ]);

      container.dispose();
    });
  });

  test('finishCorrection marca corrected, puntúa el podio y no persiste scores '
      'ni cierra la partida (el avance lo decide el host con todos listos)',
      () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      // Ronda 1 de 3, con 20 pts ya acumulados de rondas anteriores.
      ctrl.start(
        makeBastaMatch(
          totalRounds: 3,
          scores: const {'u1': 20, 'guest1': 10},
        ),
        isHost: true,
      );
      ctrl.setLetterHost('p');
      async.flushMicrotasks();
      ctrl.submitAnswer('animales', 'perro');

      // El watcher refresca el nodo con las respuestas de TODOS (las del
      // rival ya persistidas) e incluye un veto minoritario sobre la 'perro'
      // de 'u1' (1 voto de 2 jugadores, no > playerCount/2): no se anula.
      ctrl.watchMatch(
        _rivalAnswersBastaMatch().copyWith(roundPhase: 'correcting'),
      );
      async.flushMicrotasks();
      expect(ctrl.state.phase, BastaPhase.correcting);

      var done = false;
      ctrl.finishCorrection().then((_) => done = true);
      async.flushMicrotasks();
      expect(done, isTrue);

      // Podio de RONDA: fase results, la partida NO acabó y sin ganador final.
      expect(ctrl.state.phase, BastaPhase.results);
      expect(ctrl.state.isResults, isTrue);
      expect(ctrl.state.finished, isFalse);
      expect(ctrl.state.winnerId, isNull);
      expect(ctrl.state.score, isNotNull);

      // 3 categorías con palabras únicas (10 c/u) para cada jugador.
      expect(ctrl.state.score!.totalByPlayer['u1'], 30);
      expect(ctrl.state.score!.totalByPlayer['guest1'], 30);
      expect(ctrl.state.score!.breakdown['u1']!.length, 3);

      // Corrección propia terminada: se marca corrected en el nodo y se
      // reporta el acumulado (previo + ronda) al historial/stats.
      expect(fake.setBastaCorrectedCalls, [
        (matchId: 'match-test', userId: 'u1'),
      ]);
      expect(fake.lastUpdate?.finished, isTrue);
      expect(fake.lastUpdate?.score, 50);

      // NADA de marcador ni cierre aquí: el host los persiste en nextRound /
      // closeMatch, solo cuando TODOS marcan Listo.
      expect(fake.commitBastaScoresCalls, isEmpty);
      expect(fake.finishBastaMatchCalls, isEmpty);
      expect(fake.setBastaPhaseCalls, isEmpty);

      container.dispose();
    });
  });

  test('closeMatch (host, última ronda y todos listos) cierra la partida con '
      'ganador (finishBastaMatch) y finished=true', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWith(
            (ref) => Stream.value(
              UserProfile(id: 'u1', displayName: 'Ana'),
            ),
          ),
          matchRepositoryProvider.overrideWithValue(fake),
          roomRepositoryProvider.overrideWithValue(FakeRoomRepository()),
          historyRepositoryProvider.overrideWithValue(FakeHistoryRepository()),
          // Sala en curso (flujo de salas): se verifica que se borra al final.
          matchmakingControllerProvider.overrideWith(
            (ref) => _PrefilledMatchmaking(fake, ref),
          ),
        ],
      );
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      // Última ronda: 1 de 1. El rival ya marcó Listo.
      ctrl.start(makeBastaMatch(totalRounds: 1), isHost: true);
      ctrl.setLetterHost('p');
      async.flushMicrotasks();
      ctrl.watchMatch(
        makeBastaMatch(totalRounds: 1).copyWith(
          roundPhase: 'correcting',
          answers: const {
            'u1': {'animales': 'perro', 'cosas': 'silla', 'nombres': 'pablo'},
            'guest1': {'animales': 'gato', 'cosas': 'casa', 'nombres': 'pepe'},
          },
          corrected: const {'u1': true},
          ready: const {'guest1': true},
        ),
      );
      async.flushMicrotasks();
      expect(ctrl.state.phase, BastaPhase.correcting);

      var done = false;
      ctrl.finishCorrection().then((_) => done = true);
      async.flushMicrotasks();
      expect(done, isTrue);
      expect(ctrl.state.phase, BastaPhase.results);

      var closed = false;
      ctrl.closeMatch().then((_) => closed = true);
      async.flushMicrotasks();
      expect(closed, isTrue);

      // Podio FINAL: partida completa terminada, sin ganador único.
      expect(ctrl.state.finished, isTrue);
      expect(ctrl.state.phase, BastaPhase.results);
      // Empate a 30 → sin ganador único (empate).
      expect(ctrl.state.winnerId, isNull);
      expect(ctrl.state.scores, {'u1': 30, 'guest1': 30});

      // Se cierra la PARTIDA completa: finishBastaMatch con winnerId,
      // finalScores y la sala (roomId) para eliminarla.
      expect(fake.finishBastaMatchCalls, hasLength(1));
      final finishCall = fake.finishBastaMatchCalls.single;
      expect(finishCall.matchId, 'match-test');
      expect(finishCall.roomId, 'room-final');
      expect(finishCall.winnerId, isNull);
      expect(finishCall.finalScores, {'u1': 30, 'guest1': 30});
      // En la última ronda NO hay commit intermedio: todo lo hace
      // finishBastaMatch.
      expect(fake.commitBastaScoresCalls, isEmpty);

      // Guarda el resultado en el historial personal como empate.
      final history =
          container.read(historyRepositoryProvider) as FakeHistoryRepository;
      expect(history.added, hasLength(1));
      expect(history.added.single.outcome, MatchOutcome.draw);
      expect(history.added.single.score, 30);

      container.dispose();
    });
  });

  test('closeMatch (última ronda) NO espera a que los demás marquen Listo', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(totalRounds: 1), isHost: true);
      ctrl.setLetterHost('p');
      async.flushMicrotasks();
      // El rival respondió pero AÚN no marcó Listo: en la última ronda el host
      // cierra sin esperarlo (la espera solo aplica al avance entre rondas).
      ctrl.watchMatch(
        makeBastaMatch(totalRounds: 1).copyWith(
          roundPhase: 'correcting',
          answers: const {
            'u1': {'animales': 'perro', 'cosas': 'silla', 'nombres': 'pablo'},
            'guest1': {'animales': 'gato', 'cosas': 'casa', 'nombres': 'pepe'},
          },
          corrected: const {'u1': true},
        ),
      );
      async.flushMicrotasks();
      ctrl.finishCorrection();
      async.flushMicrotasks();
      expect(ctrl.state.phase, BastaPhase.results);

      var closed = false;
      ctrl.closeMatch().then((_) => closed = true);
      async.flushMicrotasks();
      expect(closed, isTrue);
      // Cierra la partida aunque el rival no esté listo.
      expect(fake.finishBastaMatchCalls, hasLength(1));
      expect(ctrl.state.finished, isTrue);
      // Empate a 30 → sin ganador único (empate).
      expect(ctrl.state.winnerId, isNull);

      container.dispose();
    });
  });

  test('finishCorrection del no-host también pasa a su podio sin esperar al '
      'host (no cierra nada)', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(), isHost: false);
      ctrl.watchMatch(
        makeBastaMatch().copyWith(letter: 'M', roundPhase: 'playing'),
      );
      ctrl.submitAnswer('animales', 'perro');
      ctrl.submitAnswer('cosas', 'silla');
      ctrl.submitAnswer('nombres', 'pablo');
      ctrl.watchMatch(
        _rivalAnswersBastaMatch().copyWith(roundPhase: 'correcting'),
      );
      async.flushMicrotasks();
      expect(ctrl.state.phase, BastaPhase.correcting);

      var done = false;
      ctrl.finishCorrection().then((_) => done = true);
      async.flushMicrotasks();
      expect(done, isTrue);

      // El no-host avanza a SU podio (marca su corrected) sin cerrar nada.
      expect(ctrl.state.phase, BastaPhase.results);
      expect(fake.setBastaCorrectedCalls, [
        (matchId: 'match-test', userId: 'u1'),
      ]);
      expect(fake.commitBastaScoresCalls, isEmpty);
      expect(fake.finishBastaMatchCalls, isEmpty);

      container.dispose();
    });
  });

  test('nextRound (host, todos listos) acumula scores y arranca la ronda 2',
      () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(
        makeBastaMatch(totalRounds: 3, scores: const {'u1': 50, 'guest1': 40}),
        isHost: true,
      );
      ctrl.setLetterHost('p');
      async.flushMicrotasks();
      // El rival respondió y ya marcó Listo; este cliente terminó de corregir.
      ctrl.watchMatch(
        _rivalAnswersBastaMatch().copyWith(
          roundPhase: 'correcting',
          corrected: const {'u1': true, 'guest1': true},
          ready: const {'guest1': true},
        ),
      );
      async.flushMicrotasks();
      ctrl.finishCorrection();
      async.flushMicrotasks();
      expect(ctrl.state.phase, BastaPhase.results);
      expect(ctrl.state.finished, isFalse);

      var done = false;
      ctrl.nextRound().then((_) => done = true);
      async.flushMicrotasks();
      expect(done, isTrue);

      // Acumulado persistido y ronda 2 arrancada en el nodo.
      expect(fake.commitBastaScoresCalls, hasLength(1));
      expect(
        fake.commitBastaScoresCalls.single.scores,
        {'u1': 80, 'guest1': 70},
      );
      expect(fake.nextBastaRoundCalls, [
        (matchId: 'match-test', currentRound: 2),
      ]);

      // Máquina local: ronda 2, ruleta, round-local limpio, flags resetea-
      // dos y marcador acumulado actualizado.
      expect(ctrl.state.currentRound, 2);
      expect(ctrl.state.phase, BastaPhase.letter);
      expect(ctrl.state.letter, '');
      expect(ctrl.state.answers, isEmpty);
      expect(ctrl.state.timeLeft, 60);
      expect(ctrl.state.winnerId, isNull);
      expect(ctrl.state.corrected, isEmpty);
      expect(ctrl.state.ready, isEmpty);
      expect(ctrl.state.scores, {'u1': 80, 'guest1': 70});

      container.dispose();
    });
  });

  test('nextRound se bloquea hasta que TODOS los demás jugadores marcan Listo',
      () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(totalRounds: 3), isHost: true);
      ctrl.setLetterHost('p');
      async.flushMicrotasks();
      // El rival respondió pero AÚN no marcó Listo.
      ctrl.watchMatch(
        _rivalAnswersBastaMatch().copyWith(
          roundPhase: 'correcting',
          corrected: const {'u1': true, 'guest1': true},
        ),
      );
      async.flushMicrotasks();
      ctrl.finishCorrection();
      async.flushMicrotasks();
      expect(ctrl.state.phase, BastaPhase.results);
      expect(ctrl.state.ready, isEmpty);

      ctrl.nextRound();
      async.flushMicrotasks();
      // Bloqueado: ni commit ni nueva ronda mientras el rival no esté listo.
      expect(fake.commitBastaScoresCalls, isEmpty);
      expect(fake.nextBastaRoundCalls, isEmpty);
      expect(ctrl.state.phase, BastaPhase.results);
      expect(ctrl.state.currentRound, 1);

      // El watcher trae el Listo del rival → el host ya puede avanzar.
      ctrl.watchMatch(
        _rivalAnswersBastaMatch().copyWith(
          roundPhase: 'correcting',
          corrected: const {'u1': true, 'guest1': true},
          ready: const {'guest1': true},
        ),
      );
      var done = false;
      ctrl.nextRound().then((_) => done = true);
      async.flushMicrotasks();
      expect(done, isTrue);
      expect(fake.nextBastaRoundCalls, [
        (matchId: 'match-test', currentRound: 2),
      ]);
      expect(ctrl.state.currentRound, 2);

      container.dispose();
    });
  });

  test('nextRound se bloquea si el host corrige primero y las respuestas del '
      'resto aún no están en el nodo', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(totalRounds: 3), isHost: true);
      ctrl.setLetterHost('p');
      async.flushMicrotasks();

      // El host ya está en el podio; el nodo AÚN no tiene respuestas del rival
      // (se están propagando tras el fin de la ronda) y el rival no marcó
      // Listo. Antes esto dejaba "sin respuestas" al rival y el host podía
      // avanzar sin esperar su Listo.
      ctrl.watchMatch(
        makeBastaMatch(totalRounds: 3).copyWith(
          roundPhase: 'correcting',
          corrected: const {'u1': true},
        ),
      );
      async.flushMicrotasks();
      ctrl.finishCorrection();
      async.flushMicrotasks();
      expect(ctrl.state.phase, BastaPhase.results);
      expect(ctrl.state.ready, isEmpty);

      ctrl.nextRound();
      async.flushMicrotasks();
      expect(fake.commitBastaScoresCalls, isEmpty);
      expect(fake.nextBastaRoundCalls, isEmpty);
      expect(ctrl.state.currentRound, 1);

      // El rival termina la corrección y marca Listo → el host ya avanza.
      ctrl.watchMatch(
        makeBastaMatch(totalRounds: 3).copyWith(
          roundPhase: 'correcting',
          corrected: const {'u1': true, 'guest1': true},
          ready: const {'guest1': true},
        ),
      );
      var done = false;
      ctrl.nextRound().then((_) => done = true);
      async.flushMicrotasks();
      expect(done, isTrue);
      expect(fake.nextBastaRoundCalls, [
        (matchId: 'match-test', currentRound: 2),
      ]);

      container.dispose();
    });
  });

  test('nextRound avanza UNA ronda aunque el stream del host notifique el '
      'nodo ya avanzado a mitad del avance', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(totalRounds: 3), isHost: true);
      ctrl.setLetterHost('p');
      async.flushMicrotasks();

      // Podio del host (ronda 1): nodo en corrección con el corrected propio.
      ctrl.watchMatch(
        makeBastaMatch(totalRounds: 3).copyWith(
          roundPhase: 'correcting',
          corrected: const {'u1': true, 'guest1': true},
          answers: _rivalAnswersBastaMatch().answers,
          ready: const {'guest1': true},
        ),
      );
      async.flushMicrotasks();
      ctrl.finishCorrection();
      async.flushMicrotasks();
      expect(ctrl.state.phase, BastaPhase.results);
      expect(ctrl.state.currentRound, 1);

      // Mientras nextRound escribe (before del repo), el stream del host
      // notifica el nodo ya avanzado a la ronda 2.
      fake.onNextBastaRound = () {
        ctrl.watchMatch(
          makeBastaMatch(totalRounds: 3, currentRound: 2).copyWith(
            roundPhase: 'letter',
            letter: '',
          ),
        );
      };

      var done = false;
      ctrl.nextRound().then((_) => done = true);
      async.flushMicrotasks();
      expect(done, isTrue);
      expect(fake.nextBastaRoundCalls, [
        (matchId: 'match-test', currentRound: 2),
      ]);
      // NO debe quedar una ronda por delante del nodo.
      expect(ctrl.state.currentRound, 2);
      expect(ctrl.state.phase, BastaPhase.letter);

      container.dispose();
    });
  });

  test('nextRound se ignora para el no-host', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      // Ya en su fase de corrección: el no-host terminó (corrected propio en
      // el nodo) y está en su podio.
      ctrl.start(
        makeBastaMatch(totalRounds: 3, roundPhase: 'correcting'),
        isHost: false,
      );
      ctrl.watchMatch(
        makeBastaMatch(totalRounds: 3).copyWith(
          roundPhase: 'correcting',
          answers: _rivalAnswersBastaMatch().answers,
          corrected: const {'u1': true},
        ),
      );
      expect(ctrl.state.phase, BastaPhase.results);

      ctrl.nextRound();
      async.flushMicrotasks();

      // El no-host sigue en el podio esperando al host.
      expect(fake.nextBastaRoundCalls, isEmpty);
      expect(fake.commitBastaScoresCalls, isEmpty);
      expect(ctrl.state.phase, BastaPhase.results);
      expect(ctrl.state.currentRound, 1);

      container.dispose();
    });
  });

  test('markReady persiste el Listo propio y es idempotente', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      // En su podio: corrected propio ya en el nodo.
      ctrl.start(makeBastaMatch(roundPhase: 'correcting'), isHost: false);
      ctrl.watchMatch(
        makeBastaMatch().copyWith(
          roundPhase: 'correcting',
          corrected: const {'u1': true},
          answers: _rivalAnswersBastaMatch().answers,
        ),
      );
      expect(ctrl.state.phase, BastaPhase.results);

      var done = false;
      ctrl.markReady().then((_) => done = true);
      async.flushMicrotasks();
      expect(done, isTrue);
      expect(fake.setBastaReadyCalls, [
        (matchId: 'match-test', userId: 'u1'),
      ]);
      expect(ctrl.state.ready, {'u1'});

      // Segunda pulsación: ya listo, no vuelve a escribir.
      ctrl.markReady();
      async.flushMicrotasks();
      expect(fake.setBastaReadyCalls, hasLength(1));

      container.dispose();
    });
  });

  test('markReady no tiene efecto fuera del podio', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(), isHost: true);
      ctrl.setLetterHost('a'); // jugando
      async.flushMicrotasks();

      ctrl.markReady();
      async.flushMicrotasks();
      expect(fake.setBastaReadyCalls, isEmpty);
      expect(ctrl.state.ready, isEmpty);

      container.dispose();
    });
  });

  test('watchMatch pasa al podio al ver su corrected en el nodo (sin esperar '
      'al host)', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(totalRounds: 3), isHost: false);
      ctrl.watchMatch(
        makeBastaMatch().copyWith(letter: 'M', roundPhase: 'playing'),
      );
      ctrl.submitAnswer('animales', 'perro');

      // El nodo sigue en 'correcting' (el host aún corrige), pero este
      // cliente ya terminó su corrección: su corrected está en el nodo.
      ctrl.watchMatch(
        makeBastaMatch().copyWith(
          roundPhase: 'correcting',
          corrected: const {'u1': true},
          answers: _rivalAnswersBastaMatch().answers,
        ),
      );
      async.flushMicrotasks();
      // 1er evento: el local pasa de playing a correcting (persistió lo suyo).
      expect(ctrl.state.phase, BastaPhase.correcting);
      // Mismo evento de nuevo: ya en correcting y su corrected en el nodo.
      ctrl.watchMatch(
        makeBastaMatch().copyWith(
          roundPhase: 'correcting',
          corrected: const {'u1': true},
          answers: _rivalAnswersBastaMatch().answers,
        ),
      );
      expect(ctrl.state.phase, BastaPhase.results);
      expect(ctrl.state.corrected, {'u1'});
      expect(ctrl.state.finished, isFalse);
      // El podio puntúa la foto autoritativa del nodo.
      expect(ctrl.state.score, isNotNull);

      container.dispose();
    });
  });

  test('watchMatch con node results y status finished marca finished y '
      'sincroniza el ganador (podio final)', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(totalRounds: 1), isHost: false);
      expect(ctrl.state.currentRound, 1);

      // El host cerró la partida: node results + status finished + winnerId.
      ctrl.watchMatch(
        makeBastaMatch(totalRounds: 1).copyWith(
          status: 'finished',
          roundPhase: 'results',
          winnerId: 'guest1',
          scores: const {'u1': 30, 'guest1': 40},
        ),
      );
      expect(ctrl.state.phase, BastaPhase.results);
      expect(ctrl.state.finished, isTrue);
      expect(ctrl.state.winnerId, 'guest1');
      expect(ctrl.state.scores, {'u1': 30, 'guest1': 40});

      container.dispose();
    });
  });

  test('watchMatch: cliente YA en su podio recibe el cierre del host '
      '(node results) y marca finished', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(
        makeBastaMatch(totalRounds: 1, roundPhase: 'correcting'),
        isHost: false,
      );

      // Llega a su podio tras corregir (corrected propio en el nodo).
      ctrl.watchMatch(
        makeBastaMatch(totalRounds: 1).copyWith(
          roundPhase: 'correcting',
          corrected: const {'u1': true},
          answers: _rivalAnswersBastaMatch().answers,
        ),
      );
      expect(ctrl.state.phase, BastaPhase.results);
      expect(ctrl.state.finished, isFalse);

      // El host cerró la partida mientras el cliente ya estaba en el podio:
      // el evento NO debe quedar atrapado por el "podio vivo".
      ctrl.watchMatch(
        makeBastaMatch(totalRounds: 1).copyWith(
          status: 'finished',
          roundPhase: 'results',
          winnerId: 'guest1',
          scores: const {'u1': 30, 'guest1': 40},
        ),
      );
      expect(ctrl.state.finished, isTrue);
      expect(ctrl.state.winnerId, 'guest1');
      expect(ctrl.state.scores, {'u1': 30, 'guest1': 40});
      expect(ctrl.state.phase, BastaPhase.results);

      container.dispose();
    });
  });

  test('watchMatch con node letter (ronda nueva) reinicia el round-local '
      'desde results', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(
        makeBastaMatch(totalRounds: 3, roundPhase: 'correcting'),
        isHost: false,
      );

      // Podio de la ronda 1 (corrected propio en el nodo, rival ya listo).
      ctrl.watchMatch(
        makeBastaMatch(totalRounds: 3, currentRound: 1).copyWith(
          roundPhase: 'correcting',
          corrected: const {'u1': true},
          answers: _rivalAnswersBastaMatch().answers,
          scores: const {'u1': 50, 'guest1': 40},
          ready: const {'u1': true, 'guest1': true},
        ),
      );
      expect(ctrl.state.phase, BastaPhase.results);

      // El host arrancó la ronda 2 (node letter, corrected/ready reseteados).
      ctrl.watchMatch(
        makeBastaMatch(totalRounds: 3, currentRound: 2).copyWith(
          roundPhase: 'letter',
          letter: '',
          scores: const {'u1': 50, 'guest1': 40},
        ),
      );
      expect(ctrl.state.phase, BastaPhase.letter);
      expect(ctrl.state.currentRound, 2);
      expect(ctrl.state.letter, '');
      expect(ctrl.state.answers, isEmpty);
      expect(ctrl.state.timeLeft, 60);
      expect(ctrl.state.corrected, isEmpty);
      expect(ctrl.state.ready, isEmpty);
      // El marcador acumulado persiste entre rondas.
      expect(ctrl.state.scores, {'u1': 50, 'guest1': 40});

      container.dispose();
    });
  });

  test('práctica: flux completo sin escrituras y podio final con finished',
      () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(matchId: '', totalRounds: 1), isHost: true);
      expect(ctrl.state.isPractice, isTrue);
      expect(ctrl.state.totalRounds, 1);
      expect(ctrl.state.currentRound, 1);

      ctrl.setLetterHost('f');
      async.flushMicrotasks();
      ctrl.submitAnswer('animales', 'flor');
      ctrl.submitAnswer('cosas', 'fresa');
      ctrl.submitAnswer('nombres', 'fede');
      expect(ctrl.state.complete, isTrue);

      var stopped = false;
      ctrl.stop().then((_) => stopped = true);
      async.flushMicrotasks();
      expect(stopped, isTrue);
      expect(ctrl.state.phase, BastaPhase.correcting);

      var called = false;
      ctrl
          .vetoWord(ownerId: 'guest1', category: 'animales', word: 'flor')
          .then((_) => called = true);
      async.flushMicrotasks();
      expect(called, isTrue);

      var done = false;
      ctrl.finishCorrection().then((_) => done = true);
      async.flushMicrotasks();
      expect(done, isTrue);

      // 3 palabras únicas en práctica (playerCount 1) → 30 pts.
      expect(ctrl.state.score, isNotNull);
      expect(ctrl.state.score!.totalByPlayer['u1'], 30);
      // Única ronda → partida completa terminada con podio final.
      expect(ctrl.state.phase, BastaPhase.results);
      expect(ctrl.state.finished, isTrue);
      expect(ctrl.state.scores, {'u1': 30});

      // 🔴 Ni una escritura a red: ni letra, ni respuestas, ni vetos, ni
      // fases, ni scores, ni corrected/listo, ni estado, ni cierre de partida.
      expect(fake.setBastaLetterCalls, isEmpty);
      expect(fake.submitAnswerCalls, isEmpty);
      expect(fake.vetoWordCalls, isEmpty);
      expect(fake.setBastaPhaseCalls, isEmpty);
      expect(fake.commitBastaScoresCalls, isEmpty);
      expect(fake.finishBastaMatchCalls, isEmpty);
      expect(fake.setBastaCorrectedCalls, isEmpty);
      expect(fake.setBastaReadyCalls, isEmpty);
      expect(fake.updateCalls, isEmpty);

      container.dispose();
    });
  });

  test('reset devuelve el controlador a un estado limpio sin timer', () {
    fakeAsync((async) {
      final fake = RecordingBastaRepo();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.start(makeBastaMatch(totalRounds: 3), isHost: true);
      ctrl.setLetterHost('r');
      async.flushMicrotasks();
      ctrl.submitAnswer('animales', 'rata');

      ctrl.reset();

      expect(ctrl.state.phase, BastaPhase.letter);
      expect(ctrl.state.letter, '');
      expect(ctrl.state.answers, isEmpty);
      expect(ctrl.state.finished, isFalse);
      expect(ctrl.state.score, isNull);
      expect(ctrl.state.error, isNull);
      // La máquina de rondas vuelve a sus valores por defecto.
      expect(ctrl.state.currentRound, 1);
      expect(ctrl.state.totalRounds, 1);
      expect(ctrl.state.scores, isEmpty);
      expect(ctrl.state.winnerId, isNull);

      // El ticker quedó cancelado: nada descuenta tras el reset.
      async.elapse(const Duration(seconds: 3));
      expect(ctrl.state.timeLeft, 0);
      expect(ctrl.state.phase, BastaPhase.letter);

      container.dispose();
    });
  });

  group('Basta LAN: vetos y avance de ronda (bug reportado por el usuario)', () {
    test(
        'applyLanVeto es idempotente: aplicar el mismo payload varias veces '
        '(mensajes duplicados / disparos espurios del listener) no invierte '
        'el veto', () {
      fakeAsync((async) {
        final fake = RecordingBastaRepo();
        final container = makeContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(bastaControllerProvider.notifier);
        ctrl.startLan(
          const LanMatchSession(
            matchId: 'm-lan',
            mode: 'basta',
            durationSeconds: 60,
            categories: ['animales', 'cosas', 'nombres'],
            rounds: 3,
          ),
          isHost: true,
        );
        async.flushMicrotasks();

        final vetoPayload = {
          'ownerId': 'guest1',
          'category': 'animales',
          'word': 'perro',
          'voterId': 'u1',
          'vetoed': true,
        };
        // El host reenvía el evento específico + un eco 'basta_phase' con el
        // mismo dato, y una vez que la clave queda en el snapshot acumulado
        // el listener de la pantalla puede volver a llamar aquí en cada
        // actualización posterior no relacionada: simula 3 aplicaciones.
        ctrl.applyLanVeto(vetoPayload);
        ctrl.applyLanVeto(vetoPayload);
        ctrl.applyLanVeto(vetoPayload);

        expect(ctrl.lanVetoCount('guest1', 'animales', 'perro'), 1);
        expect(ctrl.isVetoed('guest1', 'animales', 'perro', 'u1'), isTrue);

        // Retirar el veto (vetoed: false) también es idempotente.
        final unvetoPayload = {...vetoPayload, 'vetoed': false};
        ctrl.applyLanVeto(unvetoPayload);
        ctrl.applyLanVeto(unvetoPayload);

        expect(ctrl.lanVetoCount('guest1', 'animales', 'perro'), 0);
        expect(ctrl.isVetoed('guest1', 'animales', 'perro', 'u1'), isFalse);

        container.dispose();
      });
    });

    test(
        'applyLanBastaState solo actualiza ready/corrected cuando el dato es '
        'una List (guarda el contrato del que depende el fix de orden del '
        'merge en offline_room_controller)', () {
      fakeAsync((async) {
        final fake = RecordingBastaRepo();
        final container = makeContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(bastaControllerProvider.notifier);
        ctrl.startLan(
          const LanMatchSession(
            matchId: 'm-lan',
            mode: 'basta',
            durationSeconds: 60,
            categories: ['animales', 'cosas', 'nombres'],
            rounds: 3,
          ),
          isHost: true,
        );
        async.flushMicrotasks();

        // Snapshot correcto (post-fix): 'ready' es la lista autoritativa.
        ctrl.applyLanBastaState({'ready': ['guest1']});
        expect(ctrl.state.ready, {'guest1'});

        // Snapshot corrupto (el bug reportado): la bandera cruda del cliente
        // ('ready': true) sobrescribía la lista antes del fix de orden del
        // merge. El guard de tipo debe ignorarlo sin borrar lo ya sincronizado.
        ctrl.applyLanBastaState({'ready': true});
        expect(ctrl.state.ready, {'guest1'});

        // Mismo contrato para 'corrected'.
        ctrl.applyLanBastaState({'corrected': ['guest1']});
        expect(ctrl.state.corrected, {'guest1'});
        ctrl.applyLanBastaState({'corrected': true});
        expect(ctrl.state.corrected, {'guest1'});

        container.dispose();
      });
    });
  });

  group('Basta LAN: puntaje duplicado y palabras que no se limpian '
      '(bug reportado por el usuario)', () {
    test(
        'finishCorrection (LAN) NO duplica el puntaje: state.scores queda '
        'como estaba (solo rondas anteriores) y el total real vive en '
        'state.score.totalByPlayer', () {
      fakeAsync((async) {
        final fake = RecordingBastaRepo();
        final container = makeContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(bastaControllerProvider.notifier);
        ctrl.startLan(
          const LanMatchSession(
            matchId: 'm-lan',
            mode: 'basta',
            durationSeconds: 60,
            categories: ['animales', 'cosas', 'nombres'],
            rounds: 3,
          ),
          isHost: true,
        );
        async.flushMicrotasks();

        ctrl.lanSetLetter('p');
        async.flushMicrotasks();
        ctrl.submitAnswer('animales', 'perro');
        ctrl.submitAnswer('cosas', 'pelota');
        ctrl.submitAnswer('nombres', 'pedro');
        var done = false;
        ctrl.stop().then((_) => done = true);
        async.flushMicrotasks();
        expect(done, isTrue);
        expect(ctrl.state.phase, BastaPhase.correcting);

        ctrl.finishCorrection();
        async.flushMicrotasks();

        expect(ctrl.state.phase, BastaPhase.results);
        // 3 categorías, único jugador -> únicas (10 c/u) = 30 pts de RONDA.
        expect(ctrl.state.score?.totalByPlayer['u1'], 30);
        // `scores` NO debe incluir la ronda actual (sigue en 0, como antes
        // de corregir): antes del fix quedaba en 30, duplicando el total
        // mostrado por la pantalla del podio (scores + score.totalByPlayer).
        expect(ctrl.state.scores['u1'] ?? 0, 0);

        container.dispose();
      });
    });

    test(
        "applyLanBastaState ignora data['playerScores'] para state.scores: "
        'solo cambia con data["scores"] (evita el segundo camino de '
        'duplicado, para quien observa al rival)', () {
      fakeAsync((async) {
        final fake = RecordingBastaRepo();
        final container = makeContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(bastaControllerProvider.notifier);
        ctrl.startLan(
          const LanMatchSession(
            matchId: 'm-lan',
            mode: 'basta',
            durationSeconds: 60,
            categories: ['animales', 'cosas', 'nombres'],
            rounds: 3,
          ),
          isHost: true,
        );
        async.flushMicrotasks();

        // Snapshot con SOLO 'playerScores' (puntos de LA RONDA, no
        // acumulados): antes del fix esto pisaba `state.scores` entero.
        ctrl.applyLanBastaState({
          'playerScores': {'guest1': 30},
        });
        expect(ctrl.state.scores, isEmpty);

        // El acumulado real SOLO llega con 'scores' (lo que envían
        // nextRound/closeMatch).
        ctrl.applyLanBastaState({
          'scores': {'guest1': 30},
        });
        expect(ctrl.state.scores, {'guest1': 30});

        container.dispose();
      });
    });

    test(
        "applyLanBastaState con phase:'letter' (ronda nueva) limpia los "
        'vetos de la ronda anterior', () {
      fakeAsync((async) {
        final fake = RecordingBastaRepo();
        final container = makeContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(bastaControllerProvider.notifier);
        ctrl.startLan(
          const LanMatchSession(
            matchId: 'm-lan',
            mode: 'basta',
            durationSeconds: 60,
            categories: ['animales', 'cosas', 'nombres'],
            rounds: 3,
          ),
          isHost: true,
        );
        async.flushMicrotasks();

        ctrl.applyLanVeto({
          'ownerId': 'guest1',
          'category': 'animales',
          'word': 'perro',
          'voterId': 'u1',
          'vetoed': true,
        });
        expect(ctrl.lanVetoCount('guest1', 'animales', 'perro'), 1);

        ctrl.applyLanBastaState({'phase': 'letter'});

        expect(ctrl.lanVetoCount('guest1', 'animales', 'perro'), 0);
        expect(ctrl.isVetoed('guest1', 'animales', 'perro', 'u1'), isFalse);

        container.dispose();
      });
    });
  });

  group('Basta LAN: las palabras de quien NO paró el reloj no puntuaban '
      '(bug reportado por el usuario)', () {
    /// Arranca una ronda LAN en `playing` con una respuesta escrita y devuelve
    /// el controlador junto al espía del canal LAN.
    ({BastaController ctrl, RecordingOfflineRoom lan, ProviderContainer c})
        setUpPlaying(FakeAsync async, {required bool isHost}) {
      final lan = RecordingOfflineRoom();
      final container = ProviderContainer(
        overrides: [
          currentUserProvider.overrideWith(
            (ref) => Stream.value(
              const UserProfile(id: 'u1', displayName: 'Ana'),
            ),
          ),
          matchRepositoryProvider.overrideWithValue(RecordingBastaRepo()),
          roomRepositoryProvider.overrideWithValue(FakeRoomRepository()),
          userPrefsRepositoryProvider
              .overrideWithValue(FakeUserPrefsRepository()),
          offlineRoomControllerProvider.overrideWith((ref) => lan),
        ],
      );
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(bastaControllerProvider.notifier);
      ctrl.startLan(
        const LanMatchSession(
          matchId: 'm-lan',
          mode: 'basta',
          durationSeconds: 60,
          categories: ['animales', 'cosas', 'nombres'],
          rounds: 3,
        ),
        isHost: isHost,
      );
      async.flushMicrotasks();

      // El host difunde la letra: entramos en `playing` y escribimos algo.
      ctrl.applyLanBastaState({'phase': 'playing', 'letter': 'A'});
      async.flushMicrotasks();
      expect(ctrl.state.phase, BastaPhase.playing);
      ctrl.submitAnswer('animales', 'ardilla');

      return (ctrl: ctrl, lan: lan, c: container);
    }

    test(
        'el jugador que NO paró publica sus respuestas al entrar en '
        'correcting (host: las recuerda localmente)', () {
      fakeAsync((async) {
        final t = setUpPlaying(async, isHost: true);

        // El rival paró el reloj: nos llega la fase, no la pulsamos nosotros.
        t.ctrl.applyLanBastaState({'phase': 'correcting'});
        async.flushMicrotasks();

        expect(t.ctrl.state.phase, BastaPhase.correcting);
        // Antes del fix esta lista quedaba vacía: las respuestas nunca salían
        // del dispositivo y `scoreRound` daba 0 puntos a este jugador.
        expect(t.lan.rememberedAnswers, [
          {'animales': 'ardilla'}
        ]);

        t.c.dispose();
      });
    });

    test('el cliente que NO paró envía basta_stop con sus respuestas', () {
      fakeAsync((async) {
        final t = setUpPlaying(async, isHost: false);

        t.ctrl.applyLanBastaState({'phase': 'correcting'});
        async.flushMicrotasks();

        expect(t.lan.sent.length, 1);
        expect(t.lan.sent.single.type, 'basta_stop');
        expect(t.lan.sent.single.data['answers'], {'animales': 'ardilla'});

        t.c.dispose();
      });
    });

    test('el eco de correcting no vuelve a publicar las respuestas', () {
      fakeAsync((async) {
        final t = setUpPlaying(async, isHost: true);

        t.ctrl.applyLanBastaState({'phase': 'correcting'});
        async.flushMicrotasks();
        // El host re-difunde `basta_phase` tras agregar las respuestas: ese
        // eco llega de vuelta y NO debe disparar una segunda publicación.
        t.ctrl.applyLanBastaState({'phase': 'correcting', 'answersByPlayer': {}});
        async.flushMicrotasks();

        expect(t.lan.rememberedAnswers.length, 1);

        t.c.dispose();
      });
    });
  });
}