import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/features/basta/application/letter_roulette.dart';

/// La ruleta es determinista: la letra y la rotación final son función pura de
/// la semilla, y por eso todos los dispositivos que reciben la misma semilla
/// aterrizan en la misma letra. Estas reglas vivían parcialmente dentro del
/// widget de la ruleta.
void main() {
  group('letterFromSeed', () {
    test('la misma semilla da siempre la misma letra', () {
      for (final seed in [1, 7, 12345, 99999991]) {
        expect(letterFromSeed(seed), letterFromSeed(seed));
      }
    });

    test('la letra siempre pertenece al alfabeto de la ruleta', () {
      for (var seed = 1; seed < 200; seed++) {
        expect(kRouletteAlphabet, contains(letterFromSeed(seed)));
      }
    });
  });

  group('letterAtRotation es la inversa de landingRotationRadians', () {
    test('la rotación de aterrizaje deja la letra de la semilla bajo la flecha',
        () {
      for (var seed = 1; seed < 300; seed++) {
        final rotation = landingRotationRadians(seed);
        expect(
          letterAtRotation(rotation),
          letterFromSeed(seed),
          reason: 'la semilla $seed debe aterrizar en su propia letra',
        );
      }
    });

    test('rotaciones separadas por vueltas completas dan la misma letra', () {
      const unaVuelta = 2 * math.pi;
      final base = landingRotationRadians(42);

      expect(letterAtRotation(base), letterAtRotation(base + unaVuelta));
      expect(letterAtRotation(base), letterAtRotation(base - unaVuelta));
    });
  });

  group('LetterRoulette.spin', () {
    test('la semilla es siempre > 0 para distinguir "aún no se tiró"', () {
      final roulette = LetterRoulette(random: math.Random(1));
      for (var i = 0; i < 100; i++) {
        expect(roulette.spin().seed, greaterThan(0));
      }
    });

    test('la letra devuelta coincide con la derivada de la semilla', () {
      final roulette = LetterRoulette(random: math.Random(7));
      for (var i = 0; i < 50; i++) {
        final result = roulette.spin();
        expect(result.letter, letterFromSeed(result.seed));
      }
    });

    test('con la misma fuente aleatoria produce la misma secuencia', () {
      final a = LetterRoulette(random: math.Random(99));
      final b = LetterRoulette(random: math.Random(99));

      for (var i = 0; i < 20; i++) {
        expect(a.spin().seed, b.spin().seed);
      }
    });
  });
}
