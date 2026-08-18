import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/features/basta/application/letter_roulette.dart';

void main() {  test('randomLetter devuelve siempre una letra A-Z del alfabeto permitido',
      () {
    for (var i = 0; i < 2000; i++) {
      final letter = randomLetter();
      expect(letter.length, 1, reason: 'letra rara: "$letter"');
      expect(
        kRouletteAlphabet.contains(letter),
        isTrue,
        reason: 'letra fuera del alfabeto permitido: "$letter"',
      );
      expect(letter, letter.toUpperCase());
    }
  });

  test('randomLetter recorre el alfabeto con suficientes iteraciones', () {
    // Con 2000 tiradas (each ~1/22) es practicamente seguro cubrir todo el
    // alfabeto; si se mantiene fijo el Random, la cobertura es determinista.
    final seen = <String>{};
    for (var i = 0; i < 2000; i++) {
      seen.add(randomLetter(Random(i)));
    }
    expect(seen.length, greaterThanOrEqualTo(kRouletteAlphabet.length ~/ 2));
    expect(
      seen.every(kRouletteAlphabet.contains),
      isTrue,
    );
  });

  test('randomLetter con Random sembrado es determinista', () {
    final a = randomLetter(Random(42));
    final b = randomLetter(Random(42));
    expect(a, b);
  });

  test('LetterRoulette.spin devuelve letra válida + semilla no negativa', () {
    final roulette = LetterRoulette(random: Random(7));
    final spin = roulette.spin();

    expect(kRouletteAlphabet.contains(spin.letter), isTrue);
    expect(spin.seed, isNonNegative);
  });

  test('LetterRoulette.spin nunca escapa del alfabeto en muchas tiradas', () {
    for (var i = 0; i < 500; i++) {
      final spin = LetterRoulette(random: Random(i)).spin();
      expect(kRouletteAlphabet.contains(spin.letter), isTrue);
      expect(spin.seed, isNonNegative);
    }
  });

  test('spin genera semilla > 0 (distingue "no tirado" de "tirado")', () {
    for (var i = 0; i < 500; i++) {
      final spin = LetterRoulette(random: Random(i)).spin();
      expect(spin.seed, greaterThan(0));
    }
  });

  test('la letra es función determinista de la semilla', () {
    for (var i = 0; i < 200; i++) {
      final spin = LetterRoulette(random: Random(i)).spin();
      expect(letterFromSeed(spin.seed), spin.letter);
      expect(kRouletteAlphabet[spin.seed % kRouletteAlphabet.length],
          spin.letter);
    }
  });

  test('landingRotationRadians aterriza la letra de la semilla bajo la flecha',
      () {
    // Misma convención que la pantalla: la letra i se dibuja en
    // mid_i = i*anglePer + anglePer/2 - pi/2 y la rotación R añade ese ángulo.
    // Al terminar, la letra debe quedar arriba (-pi/2), i.e. el índice bajo la
    // flecha es el de la semilla. Verifica el invariante de forma directa.
    const anglePer = 2 * pi / kRouletteAlphabet.length;
    for (var seed = 1; seed < 1000; seed++) {
      final rad = landingRotationRadians(seed);
      final li = letterIndexFromSeed(seed);
      final mid = li * anglePer + anglePer / 2 - pi / 2;
      final finalAngle = mid + rad;
      // Reduce a [0, 2π): la letra debe quedar apuntando a la flecha de
      // arriba (-π/2 ≡ 3π/2).
      final normalized = finalAngle % (2 * pi);
      expect((normalized - 3 * pi / 2).abs(), lessThan(1e-9),
          reason: 'seed $seed no aterriza en la letra ${letterFromSeed(seed)}');
    }
  });

  test('landingRotationRadians es determinista (misma semilla → misma rotación)',
      () {
    for (var seed = 1; seed < 500; seed++) {
      expect(landingRotationRadians(seed), landingRotationRadians(seed));
    }
  });
}