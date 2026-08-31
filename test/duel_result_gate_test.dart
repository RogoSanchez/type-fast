import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/core/utils/translation_dictionary.dart';
import 'package:type_fast/features/duel/application/duel_controller.dart';
import 'package:type_fast/features/duel/application/duel_result_gate.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';
import 'package:type_fast/features/matchmaking/domain/entities/player_state.dart';
import 'package:type_fast/features/matchmaking/domain/entities/translation_round.dart';

import 'helpers/fakes.dart';

Match _duel({
  required Map<String, PlayerState> players,
  String? winnerId,
  String status = 'waiting',
}) =>
    Match.duel(
      matchId: 'm1',
      mode: GameMode.duel,
      status: status,
      players: players,
      winnerId: winnerId,
    );

void main() {
  group('canShowDuelResult', () {
    test('sin partida o sin usuario, espera', () {
      expect(canShowDuelResult(null, 'me'), isFalse);
      expect(
        canShowDuelResult(_duel(players: const {}), null),
        isFalse,
      );
    });

    test('con ganador resuelto por el servidor, muestra ya', () {
      final match = _duel(
        players: const {
          'me': PlayerState(finished: true),
          'rival': PlayerState(finished: false),
        },
        winnerId: 'me',
        status: 'finished',
      );
      expect(canShowDuelResult(match, 'me'), isTrue);
    });

    test('con empate resuelto por el servidor, muestra ya', () {
      final match = _duel(
        players: const {
          'me': PlayerState(finished: true),
          'rival': PlayerState(finished: false),
        },
        status: 'finished',
      );
      expect(canShowDuelResult(match, 'me'), isTrue);
    });

    test('mientras un rival sigue jugando, espera', () {
      final match = _duel(
        players: const {
          'me': PlayerState(finished: true),
          'rival': PlayerState(finished: false),
        },
      );
      expect(canShowDuelResult(match, 'me'), isFalse);
    });

    test('cuando todos los rivales terminaron, muestra', () {
      final match = _duel(
        players: const {
          'me': PlayerState(finished: true),
          'a': PlayerState(finished: true),
          'b': PlayerState(finished: true),
        },
      );
      expect(canShowDuelResult(match, 'me'), isTrue);
    });

    test('sin rivales (me quedé solo) muestra sin esperar a nadie', () {
      final match = _duel(players: const {'me': PlayerState(finished: true)});
      expect(canShowDuelResult(match, 'me'), isTrue);
    });
  });

  group('DuelState.direction', () {
    test('la práctica arranca con la dirección de su configuración', () {
      fakeAsync((async) {
        final container = makeContainer(FakeMatchRepository());
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(duelControllerProvider.notifier);

        ctrl.startPractice(
          const [TranslationRound(prompt: 'sol', answers: ['sun'])],
          30,
          direction: TranslationDirection.enToEs,
        );

        expect(ctrl.state.direction, TranslationDirection.enToEs);
        container.dispose();
      });
    });

    test('la partida online toma la dirección del match', () {
      fakeAsync((async) {
        final container = makeContainer(FakeMatchRepository());
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(duelControllerProvider.notifier);
        ctrl.start(makeMatch(
          GameMode.duel,
          dictDirection: 'en-es',
          rounds: const [TranslationRound(prompt: 'sun', answers: ['sol'])],
        ));
        async.flushMicrotasks();

        expect(ctrl.state.direction, TranslationDirection.enToEs);
        expect(ctrl.playedMatchId, 'match-test');
        container.dispose();
      });
    });

    test('reset olvida la partida jugada', () {
      fakeAsync((async) {
        final container = makeContainer(FakeMatchRepository());
        container.read(currentUserProvider);
        async.flushMicrotasks();

        final ctrl = container.read(duelControllerProvider.notifier);
        ctrl.startPractice(
          const [TranslationRound(prompt: 'sol', answers: ['sun'])],
          30,
        );
        ctrl.reset();

        expect(ctrl.state.phase, DuelPhase.countdown);
        expect(ctrl.playedMatchId, isNull);
        container.dispose();
      });
    });
  });
}
