import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/features/basta/application/basta_scoring.dart';

void main() {
  group('scoreRound', () {
    test('palabra única en una categoría vale 10 pts', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'perro'},
          'b': {'animales': 'gato'},
          'c': {'animales': 'pajaro'},
        },
        vetoes: const {},
        playerCount: 3,
      );

      expect(result.totalByPlayer, {'a': 10, 'b': 10, 'c': 10});
      expect(result.uniqueWords, {'perro', 'gato', 'pajaro'});
      expect(result.sharedWords, isEmpty);
      expect(result.annulledWords, isEmpty);
    });

    test('palabra compartida por 2 jugadores vale 5 pts para cada uno', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'perro'},
          'b': {'animales': 'perro'},
          'c': {'animales': 'gato'},
        },
        vetoes: const {},
        playerCount: 3,
      );

      expect(result.totalByPlayer, {'a': 5, 'b': 5, 'c': 10});
      expect(result.sharedWords, {'perro'});
      expect(result.uniqueWords, {'gato'});
      expect(result.annulledWords, isEmpty);
    });

    test('palabra compartida entre 3 jugadores vale 5 pts para cada uno', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'perro'},
          'b': {'animales': 'perro'},
          'c': {'animales': 'perro'},
        },
        vetoes: const {},
        playerCount: 3,
      );

      expect(result.totalByPlayer, {'a': 5, 'b': 5, 'c': 5});
      expect(result.sharedWords, {'perro'});
      expect(result.uniqueWords, isEmpty);
    });

    test('palabra con veto mayoritario (> playerCount/2) se anula', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'perro'},
          'b': {'animales': 'gato'},
          'c': {'animales': 'pajaro'},
        },
        vetoes: {
          'a': {
            'animales': {
              'perro': {'b': true, 'c': true},
            },
          },
        },
        playerCount: 3,
      );

      // 2 votantes > 3/2 (1.5) → la 'perro' de 'a' queda anulada.
      expect(result.totalByPlayer['a'], 0);
      expect(result.totalByPlayer['b'], 10);
      expect(result.totalByPlayer['c'], 10);
      expect(result.annulledWords, {'perro'});
      expect(result.uniqueWords, {'gato', 'pajaro'});
      expect(result.sharedWords, isEmpty);
    });

    test('veto minoritario no anula la palabra', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'perro'},
          'b': {'animales': 'gato'},
          'c': {'animales': 'pajaro'},
        },
        vetoes: {
          'a': {
            'animales': {
              'perro': {'b': true},
            },
          },
        },
        playerCount: 3,
      );

      // 1 votante no supera 3/2 → sigue valiendo 10 pts.
      expect(result.totalByPlayer['a'], 10);
      expect(result.annulledWords, isEmpty);
    });

    test('el dueño puede vetarse a sí mismo (su voto cuenta)', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'perro'},
          'b': {'animales': 'gato'},
        },
        vetoes: {
          'a': {
            'animales': {
              // El dueño vota su propia palabra + otro jugador = 2 votos de 2.
              'perro': {'a': true, 'b': true},
            },
          },
        },
        playerCount: 2,
      );

      // 2 votos > 2/2 (1) → la 'perro' de 'a' queda anulada (0 pts).
      expect(result.totalByPlayer['a'], 0);
      expect(result.totalByPlayer['b'], 10);
      expect(result.annulledWords, {'perro'});
      expect(result.uniqueWords, {'gato'});
    });

    test('el veto no afecta a la misma palabra de otro jugador', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'perro'},
          'b': {'animales': 'perro'},
          'c': {'animales': 'gato'},
        },
        vetoes: {
          'a': {
            'animales': {
              'perro': {'b': true, 'c': true},
            },
          },
        },
        playerCount: 3,
      );

      // La 'perro' de 'a' sale del emparejado; la de 'b' se queda única (10).
      expect(result.totalByPlayer, {'a': 0, 'b': 10, 'c': 10});
      expect(result.annulledWords, {'perro'});
      expect(result.uniqueWords, {'perro', 'gato'});
      expect(result.sharedWords, isEmpty);
    });

    test('un jugador con palabra nula no puntúa esa categoría', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'perro', 'colores': ''},
          'b': {'animales': 'gato', 'colores': 'azul'},
        },
        vetoes: const {},
        playerCount: 2,
      );

      expect(result.totalByPlayer, {'a': 10, 'b': 20});
      expect(result.breakdown['a'], {'animales': 10});
      expect(result.breakdown['b'], {'animales': 10, 'colores': 10});
    });

    test('sin vetos, combina únicas y compartidas entre categorías', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'perro', 'colores': 'rojo', 'frutas': 'mango'},
          'b': {'animales': 'perro', 'colores': 'azul', 'frutas': 'pera'},
          'c': {'animales': 'gato', 'colores': 'verde', 'frutas': 'pera'},
        },
        vetoes: const {},
        playerCount: 3,
      );

      // a: perro(5) + rojo(10) + mango(10) = 25
      // b: perro(5) + azul(10) + pera(5) = 20
      // c: gato(10) + verde(10) + pera(5) = 25
      expect(result.totalByPlayer, {'a': 25, 'b': 20, 'c': 25});
      expect(result.sharedWords, {'perro', 'pera'});
      expect(result.uniqueWords, {'rojo', 'mango', 'azul', 'verde', 'gato'});
    });

    test('palabras que solo difieren en mayúsculas o acentos son iguales', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'Camión'},
          'b': {'animales': 'camion'},
          'c': {'animales': 'BICICLETA'},
        },
        vetoes: const {},
        playerCount: 3,
      );

      // 'Camión' y 'camion' se normalizan igual → compartida (5 c/u).
      expect(result.totalByPlayer, {'a': 5, 'b': 5, 'c': 10});
      expect(result.sharedWords, {'camion'});
      expect(result.uniqueWords, {'bicicleta'});
      expect(result.annulledWords, isEmpty);
    });

    test('los votos contra variantes con acento cuentan para la misma palabra',
        () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'camion'},
          'b': {'animales': 'gato'},
          'c': {'animales': 'pajaro'},
        },
        vetoes: {
          'a': {
            'animales': {
              'camión': {'b': true, 'c': true},
            },
          },
        },
        playerCount: 3,
      );

      expect(result.totalByPlayer['a'], 0);
      expect(result.annulledWords, {'camion'});
    });

    test('con playerCount par se exige más de la mitad estricta', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'perro'},
          'b': {'animales': 'gato'},
          'c': {'animales': 'pajaro'},
          'd': {'animales': 'leon'},
        },
        vetoes: {
          'a': {
            'animales': {
              'perro': {'b': true, 'c': true},
            },
          },
        },
        playerCount: 4,
      );

      // 2 votos === playerCount/2 (2), no es > → no se anula.
      expect(result.totalByPlayer['a'], 10);
      expect(result.annulledWords, isEmpty);
    });

    test('palabras en categorías distintas no compiten entre sí', () {
      final result = scoreRound(
        answers: {
          'a': {'animales': 'perro'},
          'b': {'ciudades': 'perro'},
        },
        vetoes: const {},
        playerCount: 2,
      );

      expect(result.totalByPlayer, {'a': 10, 'b': 10});
      expect(result.uniqueWords, {'perro'});
      expect(result.sharedWords, isEmpty);
    });

    // playerCount es un parámetro *required* de scoreRound (no hay valor por
    // defecto): el test anterior siempre lo pasa explícitamente, y su umbral
    // de veto se valida en los casos de mayoría/minoría y del límite par.
  });
}