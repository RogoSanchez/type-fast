import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/features/matchmaking/data/repositories/firebase_match_repository.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';

void main() {
  group('FirebaseMatchRepository.computeWinner', () {
    test('duel: gana quien más rondas acertó (score)', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 7},
        'b': <Object?, Object?>{'finished': true, 'score': 9},
      };
      final result =
          FirebaseMatchRepository.computeWinner(players, GameMode.duel);
      expect(result.resolved, isTrue);
      expect(result.winnerId, 'b');
    });

    test('duel: desempata por WPM con score igual', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 7, 'wpm': 60},
        'b': <Object?, Object?>{'finished': true, 'score': 7, 'wpm': 72},
      };
      expect(
        FirebaseMatchRepository.computeWinner(players, GameMode.duel)
            .winnerId,
        'b',
      );
    });

    test('duel: a score igual gana quien menos palabras cambió (skips)', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 7, 'skips': 3},
        'b': <Object?, Object?>{'finished': true, 'score': 7, 'skips': 1},
      };
      expect(
        FirebaseMatchRepository.computeWinner(players, GameMode.duel)
            .winnerId,
        'b',
      );
    });

    test('duel: con score y skips iguales desempata por WPM', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{
          'finished': true,
          'score': 7,
          'skips': 2,
          'wpm': 60,
        },
        'b': <Object?, Object?>{
          'finished': true,
          'score': 7,
          'skips': 2,
          'wpm': 80,
        },
      };
      expect(
        FirebaseMatchRepository.computeWinner(players, GameMode.duel)
            .winnerId,
        'b',
      );
    });

    test('duel: score, skips y WPM iguales → empate (winnerId null)', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{
          'finished': true,
          'score': 7,
          'skips': 2,
          'wpm': 60,
        },
        'b': <Object?, Object?>{
          'finished': true,
          'score': 7,
          'skips': 2,
          'wpm': 60,
        },
      };
      final result =
          FirebaseMatchRepository.computeWinner(players, GameMode.duel);
      expect(result.resolved, isTrue);
      expect(result.winnerId, isNull);
    });

    test('duel: el score manda sobre los cambios', () {
      final players = <Object?, Object?>{
        // 'a' cambió menos pero acertó menos: pierde por score.
        'a': <Object?, Object?>{'finished': true, 'score': 5, 'skips': 0},
        'b': <Object?, Object?>{'finished': true, 'score': 9, 'skips': 6},
      };
      expect(
        FirebaseMatchRepository.computeWinner(players, GameMode.duel)
            .winnerId,
        'b',
      );
    });

    test('duel: resuelve el ganador entre 3 jugadores', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 7, 'skips': 1},
        'b': <Object?, Object?>{'finished': true, 'score': 12, 'skips': 3},
        'c': <Object?, Object?>{'finished': true, 'score': 9, 'skips': 0},
      };
      expect(
        FirebaseMatchRepository.computeWinner(
          players,
          GameMode.duel,
        ).winnerId,
        // Mayor score (b). Aunque 'c' cambió menos, el score manda.
        'b',
      );
    });

    test('duel: a score igual entre 3 define por skips', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 8, 'skips': 2},
        'b': <Object?, Object?>{'finished': true, 'score': 8, 'skips': 0},
        'c': <Object?, Object?>{'finished': true, 'score': 8, 'skips': 5},
      };
      expect(
        FirebaseMatchRepository.computeWinner(players, GameMode.duel)
            .winnerId,
        'b',
      );
    });

    test('duel: con N jugadores no resuelve hasta que todos terminan', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 7},
        'b': <Object?, Object?>{'finished': false},
        'c': <Object?, Object?>{'finished': true, 'score': 9},
      };
      expect(
        FirebaseMatchRepository.computeWinner(players, GameMode.duel)
            .resolved,
        isFalse,
      );
    });

    test('duel: no resuelve hasta que ambos terminan el temporizador', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 7},
        'b': <Object?, Object?>{'finished': false},
      };
      expect(
        FirebaseMatchRepository.computeWinner(players, GameMode.duel)
            .resolved,
        isFalse,
      );
    });

    test('sprint: gana quien tenga más score', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 20},
        'b': <Object?, Object?>{'finished': true, 'score': 30},
      };
      expect(
        FirebaseMatchRepository.computeWinner(players, GameMode.sprint)
            .winnerId,
        'b',
      );
    });

    test('sprint: desempata por WPM con score igual', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 20, 'wpm': 60},
        'b': <Object?, Object?>{'finished': true, 'score': 20, 'wpm': 70},
      };
      expect(
        FirebaseMatchRepository.computeWinner(players, GameMode.sprint)
            .winnerId,
        'b',
      );
    });

    test('sprint: score y WPM iguales → empate (winnerId null)', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 20, 'wpm': 60},
        'b': <Object?, Object?>{'finished': true, 'score': 20, 'wpm': 60},
      };
      final result =
          FirebaseMatchRepository.computeWinner(players, GameMode.sprint);
      expect(result.resolved, isTrue);
      expect(result.winnerId, isNull);
    });

    test('sprint: no resuelve hasta que ambos terminan', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 20},
        'b': <Object?, Object?>{'finished': false},
      };
      expect(
        FirebaseMatchRepository.computeWinner(players, GameMode.sprint)
            .resolved,
        isFalse,
      );
    });

    test('N jugadores: con allowUnfinished resuelve aunque alguien no termine',
        () {
      // Un jugador se desconectó ('b' nunca reporta finished).
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 20},
        'b': <Object?, Object?>{'finished': false, 'score': 0},
        'c': <Object?, Object?>{'finished': true, 'score': 30},
      };
      expect(
        FirebaseMatchRepository.computeWinner(
          players,
          GameMode.sprint,
          allowUnfinished: true,
        ).winnerId,
        'c',
      );
    });

    test('N jugadores: sin allowUnfinished y con alguien pendiente no resuelve',
        () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 20},
        'b': <Object?, Object?>{'finished': false},
        'c': <Object?, Object?>{'finished': true, 'score': 30},
      };
      expect(
        FirebaseMatchRepository.computeWinner(
          players,
          GameMode.sprint,
        ).resolved,
        isFalse,
      );
    });

    test('duel: allowUnfinished ordena a los ausentes como últimos', () {
      final players = <Object?, Object?>{
        'a': <Object?, Object?>{'finished': true, 'score': 8, 'skips': 2},
        'b': <Object?, Object?>{'finished': false},
        'c': <Object?, Object?>{'finished': true, 'score': 9, 'skips': 0},
      };
      expect(
        FirebaseMatchRepository.computeWinner(
          players,
          GameMode.duel,
          allowUnfinished: true,
        ).winnerId,
        'c',
      );
    });
  });
}
