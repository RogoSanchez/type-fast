import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/core/providers.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/sprint/application/sprint_controller.dart';

import 'helpers/fakes.dart';

void main() {
  test('sprint: countdown -> playing y completar palabras aumenta marcador',
      () {
    fakeAsync((async) {
      final fake = FakeMatchRepository();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(sprintControllerProvider.notifier);
      ctrl.start(makeMatch(GameMode.sprint,
          wordList: const ['hola', 'mundo', 'tecla'], duration: 60));

      async.elapse(const Duration(seconds: 3));
      expect(ctrl.state.phase, SprintPhase.playing);

      // Dejar caer/crear la primera palabra.
      async.elapse(const Duration(seconds: 1));
      final first = ctrl.state.words.first.text;

      for (final ch in first.split('')) {
        ctrl.typeCharacter(ch);
      }
      async.flushMicrotasks();
      expect(ctrl.state.currentWordIndex, greaterThanOrEqualTo(1));
      expect(ctrl.state.totalChars, greaterThanOrEqualTo(first.length));

      // Carácter incorrecto incrementa errores y no avanza.
      final wordsBefore = ctrl.state.currentWordIndex;
      ctrl.typeCharacter('@');
      expect(ctrl.state.errors, greaterThan(0));
      expect(ctrl.state.currentWordIndex, wordsBefore);

      container.dispose();
    });
  });

  test('sprint: al terminar el tiempo reporta estado final finished:true', () {
    fakeAsync((async) {
      final fake = FakeMatchRepository();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(sprintControllerProvider.notifier);
      ctrl.start(makeMatch(GameMode.sprint,
          wordList: const ['hola'], duration: 60));

      async.elapse(const Duration(seconds: 3));
      // Agotar el tiempo restante (60s) para forzar el cierre.
      async.elapse(const Duration(seconds: 60));

      expect(ctrl.state.phase, SprintPhase.finished);
      expect(ctrl.state.finished, isTrue);
      // El estado final se reportó con finished:true.
      expect(fake.lastUpdate?.finished, isTrue);
      expect(fake.lastUpdate?.score, ctrl.state.currentWordIndex);
      // Se disparó la resolución autoritativa del ganador.
      expect(fake.winnerResolutions, isNotEmpty);

      container.dispose();
    });
  });

  test('sprint: quit reporta final y resuelve ganador', () {
    fakeAsync((async) {
      final fake = FakeMatchRepository();
      final container = makeContainer(fake);
      container.read(currentUserProvider);
      async.flushMicrotasks();

      final ctrl = container.read(sprintControllerProvider.notifier);
      ctrl.start(makeMatch(GameMode.sprint,
          wordList: const ['hola'], duration: 60));
      async.elapse(const Duration(seconds: 3));

      ctrl.quit();
      async.flushMicrotasks();

      expect(ctrl.state.finished, isTrue);
      expect(fake.lastUpdate?.finished, isTrue);
      expect(fake.winnerResolutions, isNotEmpty);
      container.dispose();
    });
  });
}