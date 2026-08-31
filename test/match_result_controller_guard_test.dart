import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/auth/domain/entities/user_profile.dart';
import 'package:type_fast/features/matchmaking/application/matchmaking_controller.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';
import 'package:type_fast/features/sprint/application/match_result_controller.dart'
    show matchResultControllerProvider;
import 'package:type_fast/features/sprint/application/sprint_controller.dart';

import 'helpers/fakes.dart';

/// Regresión: jugar una partida, volver al menú y crear una nueva llevaba
/// directo a `/result` con el marcador de la partida VIEJA, y de paso
/// otorgaba de nuevo las monedas de victoria sin haber jugado la nueva.
///
/// Causa: `SprintController` (y `DuelController`) son providers globales que
/// sobreviven entre partidas. Al terminar la partida A su estado queda
/// `finished:true`; si `activeMatchProvider` ya apunta a otra partida antes de
/// que el arranque asíncrono de esa partida reinicie el controller,
/// `MatchResultController.saveResult()` vería el `matchId` nuevo pero un
/// estado `finished` residual de la partida vieja, y guardaría/premiaría una
/// partida que nadie jugó.
///
/// El arreglo: `saveResult` solo actúa si el controller del modo dice haber
/// jugado REALMENTE el `matchId` de la partida activa (`playedMatchId`).
void main() {
  ProviderContainer container(
    FakeMatchRepository repo,
    FakeHistoryRepository history,
    Match activeMatch,
  ) {
    return ProviderContainer(overrides: [
      currentUserProvider.overrideWith(
        (ref) => Stream.value(const UserProfile(id: 'u1', displayName: 'Ana')),
      ),
      matchRepositoryProvider.overrideWithValue(repo),
      roomRepositoryProvider.overrideWithValue(FakeRoomRepository()),
      userPrefsRepositoryProvider.overrideWithValue(FakeUserPrefsRepository()),
      historyRepositoryProvider.overrideWithValue(history),
      // `activeMatchProvider` normalmente sale de la sala/matchmaking; aquí se
      // fija directo porque lo que se prueba es la guarda de
      // `MatchResultController`, no esa plomería (ya cubierta en otros tests).
      activeMatchProvider.overrideWith((ref) => Stream.value(activeMatch)),
    ]);
  }

  test('no guarda ni premia un match que el controller no jugó', () {
    fakeAsync((async) {
      final history = FakeHistoryRepository();
      final c = container(
        FakeMatchRepository(),
        history,
        makeMatch(GameMode.sprint, wordList: const ['hola'], duration: 1),
      );
      addTearDown(c.dispose);
      c.read(currentUserProvider);
      // Instancia el stream de `activeMatchProvider`: como cualquier
      // `StreamProvider`, su primer valor solo llega tras un tick posterior a
      // su creación, así que hace falta un `flushMicrotasks` DESPUÉS de leerlo
      // por primera vez (no antes).
      c.read(activeMatchProvider);
      async.flushMicrotasks();

      final ctrl = c.read(sprintControllerProvider.notifier);
      ctrl.start(makeMatch(GameMode.sprint, wordList: const ['hola'], duration: 1));
      async.elapse(const Duration(seconds: 4));
      async.flushMicrotasks();
      expect(c.read(sprintControllerProvider).finished, isTrue);

      // `activeMatchProvider` sigue apuntando a 'match-test' (mismo id fijo
      // del fake), pero el controller "olvida" haberla jugado: es el mismo
      // hueco temporal que deja el arranque asíncrono de una partida nueva
      // antes de terminar.
      ctrl.reset();
      expect(ctrl.playedMatchId, isNull);

      c.read(matchResultControllerProvider).saveResult();
      async.flushMicrotasks();

      expect(history.addCalls, 0,
          reason: 'no debe guardar historial de una partida no jugada');
    });
  });

  test('guarda cuando el controller sí jugó ese matchId, y solo una vez', () {
    fakeAsync((async) {
      final history = FakeHistoryRepository();
      final c = container(
        FakeMatchRepository(),
        history,
        makeMatch(GameMode.sprint, wordList: const ['hola'], duration: 1),
      );
      addTearDown(c.dispose);
      c.read(currentUserProvider);
      // Instancia el stream de `activeMatchProvider`: como cualquier
      // `StreamProvider`, su primer valor solo llega tras un tick posterior a
      // su creación, así que hace falta un `flushMicrotasks` DESPUÉS de leerlo
      // por primera vez (no antes).
      c.read(activeMatchProvider);
      async.flushMicrotasks();

      final ctrl = c.read(sprintControllerProvider.notifier);
      ctrl.start(makeMatch(GameMode.sprint, wordList: const ['hola'], duration: 1));
      async.elapse(const Duration(seconds: 4));
      async.flushMicrotasks();
      expect(ctrl.playedMatchId, 'match-test');

      c.read(matchResultControllerProvider).saveResult();
      async.flushMicrotasks();
      expect(history.addCalls, 1);

      // Guardar dos veces (rebuild / reentrada por ruta) no debe duplicar.
      c.read(matchResultControllerProvider).saveResult();
      async.flushMicrotasks();
      expect(history.addCalls, 1);
    });
  });
}
