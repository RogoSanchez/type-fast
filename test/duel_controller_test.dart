import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/duel/application/duel_controller.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';
import 'package:type_fast/features/matchmaking/domain/entities/player_state.dart';
import 'package:type_fast/features/matchmaking/domain/entities/translation_round.dart';
import 'package:type_fast/features/offline/domain/entities/lan_match_session.dart';

import 'helpers/fakes.dart';

void main() {
  test('duelo: countdown -> playing -> aciertos avanzan y errores no', () {
    fakeAsync((async) {
      final fake = FakeMatchRepository();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(duelControllerProvider.notifier);
      final match = makeMatch(
        GameMode.duel,
        rounds: [
          TranslationRound(
            prompt: 'correr',
            answers: ['run'],
            category: 'verbos',
          ),
          TranslationRound(
            prompt: 'casa',
            answers: ['house', 'home'],
            category: 'sustantivos',
          ),
        ],
        duration: 20,
      );
      ctrl.start(match);

      // Countdown de 3s.
      async.elapse(const Duration(seconds: 3));
      expect(ctrl.state.phase, DuelPhase.playing);

      // Respuesta incorrecta: cuenta error y no avanza.
      ctrl.submit('walk');
      expect(ctrl.state.score, 0);
      expect(ctrl.state.errors, 1);
      expect(ctrl.state.roundIndex, 0);

      // Acierto con la respuesta exacta.
      ctrl.submit('run');
      expect(ctrl.state.score, 1);
      expect(ctrl.state.roundIndex, 1);

      // Segunda ronda con MULTI-respuesta: cualquiera es válida.
      ctrl.submit('house');
      expect(ctrl.state.score, 2);
      expect(ctrl.state.complete, isTrue);
      async.flushMicrotasks();

      expect(ctrl.state.phase, DuelPhase.finished);
      // El estado final se reportó con finished:true y score = aciertos.
      expect(fake.lastUpdate?.finished, isTrue);
      expect(fake.lastUpdate?.score, 2);
      // Se disparó la resolución autoritativa del ganador.
      expect(fake.winnerResolutions, isNotEmpty);

      container.dispose();
    });
  });

  test('duelo: se aceptan respuestas alternativas de la lista', () {
    fakeAsync((async) {
      final fake = FakeMatchRepository();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(duelControllerProvider.notifier);
      ctrl.start(
        makeMatch(
          GameMode.duel,
          rounds: [
            TranslationRound(
              prompt: 'inteligente',
              answers: ['smart', 'clever'],
              category: 'adjetivos',
            ),
          ],
          duration: 20,
        ),
      );
      async.elapse(const Duration(seconds: 3));

      // 'CLEVER' (mayúsculas y espacios) también es válida.
      ctrl.submit('  CLEVER ');
      expect(ctrl.state.score, 1);
      expect(ctrl.state.complete, isTrue);
      container.dispose();
    });
  });

  test('duelo: cambiar palabra no acierta ni falla y cuenta como desempate',
      () {
    fakeAsync((async) {
      final fake = FakeMatchRepository();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(duelControllerProvider.notifier);
      ctrl.start(
        makeMatch(
          GameMode.duel,
          rounds: [
            TranslationRound(
              prompt: 'correr',
              answers: ['run'],
              category: 'verbos',
            ),
            TranslationRound(
              prompt: 'casa',
              answers: ['house', 'home'],
              category: 'sustantivos',
            ),
          ],
          duration: 20,
        ),
      );
      async.elapse(const Duration(seconds: 3));

      // No sé la palabra: skip a la siguiente ronda.
      ctrl.skip();
      expect(ctrl.state.skips, 1);
      expect(ctrl.state.score, 0);
      expect(ctrl.state.errors, 0);
      expect(ctrl.state.roundIndex, 1);

      // Acierto la segunda: el estado final incluye los cambios.
      ctrl.submit('house');
      async.flushMicrotasks();

      expect(ctrl.state.finished, isTrue);
      expect(fake.lastUpdate?.score, 1);
      expect(fake.lastUpdate?.skips, 1);
      container.dispose();
    });
  });

  test('duelo: watchRival elige al líder entre varios jugadores', () {
    fakeAsync((async) {
      final fake = FakeMatchRepository();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(duelControllerProvider.notifier);
      ctrl.watchRival(
        Match.duel(
          matchId: 'm',
          mode: GameMode.duel,
          players: const {
            'u1': PlayerState(displayName: 'Tú', score: 3, skips: 1),
            'guest1': PlayerState(displayName: 'A', score: 5, skips: 0),
            'guest2': PlayerState(displayName: 'B', score: 9, skips: 2),
          },
        ),
      );
      // El rival mostrado es el de mayor score (el líder), no el primero.
      expect(ctrl.state.rivalScore, 9);
      expect(ctrl.state.rivalSkips, 2);
      container.dispose();
    });
  });

  test('duelo: quit reporta final y resuelve ganador', () {
    fakeAsync((async) {
      final fake = FakeMatchRepository();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(duelControllerProvider.notifier);
      ctrl.start(
        makeMatch(
          GameMode.duel,
          rounds: [
            TranslationRound(
              prompt: 'correr',
              answers: ['run'],
              category: 'verbos',
            ),
          ],
          duration: 20,
        ),
      );
      async.elapse(const Duration(seconds: 3));

      ctrl.quit();
      async.flushMicrotasks();

      expect(ctrl.state.finished, isTrue);
      expect(fake.lastUpdate?.finished, isTrue);
      expect(fake.winnerResolutions, isNotEmpty);
      container.dispose();
    });
  });

  test(
      'duelo LAN: startLan usa session.duelRounds tal cual (paridad host/invitado), sin consultar el diccionario',
      () {
    fakeAsync((async) {
      final fake = FakeMatchRepository();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final sharedRounds = const [
        TranslationRound(
          prompt: 'correr',
          answers: ['run'],
          category: 'verbos',
        ),
        TranslationRound(
          prompt: 'casa',
          answers: ['house', 'home'],
          category: 'sustantivos',
        ),
      ];

      final ctrl = container.read(duelControllerProvider.notifier);
      ctrl.startLan(
        LanMatchSession(
          matchId: 'm-lan',
          mode: 'duel',
          durationSeconds: 20,
          duelRounds: sharedRounds.map((r) => r.toJson()).toList(),
        ),
      );
      async.flushMicrotasks();

      // Las rondas del estado son EXACTAMENTE las de la sesión (mismo
      // prompt/answers/category y mismo orden), no una generación local.
      expect(ctrl.state.rounds, equals(sharedRounds));

      container.dispose();
    });
  });

  group('duelo práctica (un jugador, sin red)', () {
    test('startPractice: submit/skip -> finished SIN escrituras', () {
      fakeAsync((async) {
        final fake = FakeMatchRepository();
        final container = makeContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(duelControllerProvider.notifier);
        ctrl.startPractice(
          const [
            TranslationRound(
              prompt: 'correr',
              answers: ['run'],
              category: 'verbos',
            ),
            TranslationRound(
              prompt: 'casa',
              answers: ['house', 'home'],
              category: 'sustantivos',
            ),
          ],
          30,
        );

        expect(ctrl.state.isPractice, isTrue);
        async.elapse(const Duration(seconds: 3));
        expect(ctrl.state.phase, DuelPhase.playing);

        ctrl.skip();
        expect(ctrl.state.skips, 1);
        expect(ctrl.state.roundIndex, 1);

        ctrl.submit('house');
        async.flushMicrotasks();

        expect(ctrl.state.finished, isTrue);
        expect(ctrl.state.phase, DuelPhase.finished);
        // 🔴 Ni una escritura a Firebase ni resolución de ganador.
        expect(fake.updateCalls, isEmpty);
        expect(fake.winnerResolutions, isEmpty);
        expect(fake.finishMatchCalls, isEmpty);

        container.dispose();
      });
    });

    test('startPractice: accuracy correcta en respuestas mixtas', () {
      fakeAsync((async) {
        final fake = FakeMatchRepository();
        final container = makeContainer(fake);
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(duelControllerProvider.notifier);
        ctrl.startPractice(
          const [
            TranslationRound(
              prompt: 'correr',
              answers: ['run'],
              category: 'verbos',
            ),
            TranslationRound(
              prompt: 'casa',
              answers: ['house'],
              category: 'sustantivos',
            ),
            TranslationRound(
              prompt: 'perro',
              answers: ['dog'],
              category: 'animales',
            ),
          ],
          30,
        );
        async.elapse(const Duration(seconds: 3));

        ctrl.submit('walk'); // error
        ctrl.submit('run'); // acierto (score=1)
        ctrl.skip(); // skip de 'casa' (no suma a la precisión)
        ctrl.submit('dog'); // acierto (score=2) -> complete -> finished
        async.flushMicrotasks();

        // accuracy = score / (score + errors) = 2/3 (los skips no cuentan).
        expect(ctrl.state.accuracy, closeTo(2 / 3, 0.0001));
        expect(ctrl.state.finished, isTrue);
        expect(fake.updateCalls, isEmpty);

        container.dispose();
      });
    });
  });
}