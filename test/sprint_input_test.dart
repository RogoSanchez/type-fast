import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';
import 'package:type_fast/features/matchmaking/domain/entities/player_state.dart';
import 'package:type_fast/features/sprint/application/sprint_controller.dart';
import 'package:type_fast/features/sprint/application/sprint_leaderboard.dart';

import 'helpers/fakes.dart';

/// Deja el sprint en fase `playing` con las palabras de [pool] ya en pantalla,
/// para poder razonar sobre el buffer sin que el spawner meta ruido.
///
/// Las palabras aparecen en el orden de [pool], una cada 1,4 s tras la primera
/// (a los 0,8 s de empezar a jugar): [playSeconds] controla cuántas dio tiempo
/// a que aparezcan.
SprintController _playingWith(
  FakeAsync async,
  List<String> pool, {
  int playSeconds = 1,
}) {
  final container = makeContainer(FakeMatchRepository());
  container.read(currentUserProvider);
  async.flushMicrotasks();

  final ctrl = container.read(sprintControllerProvider.notifier);
  ctrl.start(makeMatch(GameMode.sprint, wordList: pool, duration: 60));
  // 3 s de cuenta atrás + el tiempo de juego pedido.
  async.elapse(Duration(seconds: 3 + playSeconds));
  return ctrl;
}

void main() {
  group('SprintController.onRawInput', () {
    test('teclear letra a letra rellena el buffer', () {
      fakeAsync((async) {
        final ctrl = _playingWith(async, const ['mundo']);

        expect(ctrl.onRawInput('m'), isFalse);
        expect(ctrl.state.inputBuffer, 'm');
        expect(ctrl.onRawInput('mu'), isFalse);
        expect(ctrl.state.inputBuffer, 'mu');
        expect(ctrl.state.totalChars, 2);
        expect(ctrl.state.errors, 0);
      });
    });

    test('borrar un carácter recorta el buffer sin contar error', () {
      fakeAsync((async) {
        final ctrl = _playingWith(async, const ['mundo']);

        ctrl.onRawInput('m');
        ctrl.onRawInput('mu');
        expect(ctrl.onRawInput('m'), isFalse);
        expect(ctrl.state.inputBuffer, 'm');
        expect(ctrl.state.errors, 0);
      });
    });

    test('borrado múltiple de golpe (selección + suprimir) vacía el buffer', () {
      fakeAsync((async) {
        final ctrl = _playingWith(async, const ['mundo']);

        ctrl.onRawInput('mun');
        expect(ctrl.state.inputBuffer, 'mun');

        // El campo pasa de 'mun' a '' en un solo evento.
        expect(ctrl.onRawInput(''), isFalse);
        expect(ctrl.state.inputBuffer, isEmpty);
        // Vaciar el campo no dispara un `clear` (ya está vacío).
      });
    });

    test('pegar varias letras de golpe las procesa todas', () {
      fakeAsync((async) {
        final ctrl = _playingWith(async, const ['mundo']);

        // El espejo de un solo carácter perdía 'un' y solo tecleaba 'm'.
        expect(ctrl.onRawInput('mun'), isFalse);
        expect(ctrl.state.inputBuffer, 'mun');
        expect(ctrl.state.totalChars, 3);
        expect(ctrl.state.errors, 0);
      });
    });

    test('reescritura del IME (reemplazo total) se resincroniza por prefijo',
        () {
      fakeAsync((async) {
        final ctrl = _playingWith(async, const ['mundo']);

        ctrl.onRawInput('mun');
        // El IME sustituye 'mun' por 'mu' + otra letra en un único evento.
        expect(ctrl.onRawInput('mud'), isFalse);
        // 'mud' no es prefijo de 'mundo': el error deja el buffer en 'mu'.
        expect(ctrl.state.inputBuffer, 'mu');
        expect(ctrl.state.errors, 1);
      });
    });

    test('completar la palabra pide vaciar el campo y cuenta una palabra', () {
      fakeAsync((async) {
        // Dos palabras en pantalla: al completar la primera queda 'pan' viva,
        // para poder seguir tecleando después del vaciado.
        final ctrl = _playingWith(async, const ['sol', 'pan'], playSeconds: 3);

        ctrl.onRawInput('so');
        expect(ctrl.onRawInput('sol'), isTrue);
        expect(ctrl.state.inputBuffer, isEmpty);
        expect(ctrl.state.currentWordIndex, 1);

        // Tras el vaciado el espejo interno también se reinicia: la siguiente
        // pulsación se interpreta como el primer carácter, no como un borrado.
        ctrl.onRawInput('p');
        expect(ctrl.state.inputBuffer, 'p');
        expect(ctrl.state.errors, 0);
      });
    });

    test('un carácter que no encaja con ninguna palabra cuenta error y limpia',
        () {
      fakeAsync((async) {
        final ctrl = _playingWith(async, const ['mundo']);

        expect(ctrl.onRawInput('z'), isTrue);
        expect(ctrl.state.errors, 1);
        expect(ctrl.state.inputBuffer, isEmpty);
      });
    });
  });

  group('sprintLeaderboard', () {
    Match matchWith(Map<String, PlayerState> players) => Match.sprint(
          matchId: 'm1',
          mode: GameMode.sprint,
          players: players,
        );

    test('excluye al propio jugador y ordena por progreso descendente', () {
      final podium = sprintLeaderboard(
        matchWith({
          'me': const PlayerState(displayName: 'Yo', progress: 0.9),
          'a': const PlayerState(displayName: 'Ana', progress: 0.2),
          'b': const PlayerState(displayName: 'Beto', progress: 0.7),
        }),
        'me',
      );

      expect(podium.map((p) => p.displayName), ['Beto', 'Ana']);
    });

    test('recorta al top 3', () {
      final players = {
        for (var i = 0; i < 6; i++)
          'p$i': PlayerState(displayName: 'P$i', progress: i / 10),
      };
      final podium = sprintLeaderboard(matchWith(players), 'me');

      expect(podium, hasLength(kSprintLeaderboardSize));
      expect(podium.map((p) => p.displayName), ['P5', 'P4', 'P3']);
    });

    test('sin partida (práctica o LAN) devuelve lista vacía', () {
      expect(sprintLeaderboard(null, 'me'), isEmpty);
    });
  });
}
