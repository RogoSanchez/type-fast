import 'package:flutter_test/flutter_test.dart';
import 'package:type_fast/features/history/domain/entities/global_stats.dart';
import 'package:type_fast/features/history/domain/entities/match_record.dart';
import 'package:type_fast/features/matchmaking/domain/entities/game_mode.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match.dart';
import 'package:type_fast/features/matchmaking/domain/entities/match_outcome.dart';
import 'package:type_fast/features/matchmaking/domain/entities/player_state.dart';
import 'package:type_fast/features/sprint/application/match_result_controller.dart';

/// Ranking, determinación de ganador y agregación de estadísticas: lógica que
/// antes se recalculaba dentro del `build()` de las pantallas de resultado.
void main() {
  Match matchWith(
    Map<String, PlayerState> players, {
    String? winnerId,
    String status = 'waiting',
    GameMode mode = GameMode.sprint,
  }) =>
      Match.sprint(
        matchId: 'm1',
        mode: mode,
        status: status,
        players: players,
        winnerId: winnerId,
      );

  group('MatchResultView.rankPlayers', () {
    test('ordena por score descendente', () {
      final ranked = MatchResultView.rankPlayers(
        matchWith({
          'a': const PlayerState(score: 3),
          'b': const PlayerState(score: 9),
          'c': const PlayerState(score: 6),
        }),
        isDuel: false,
      );

      expect(ranked.map((e) => e.key), ['b', 'c', 'a']);
    });

    test('sprint: empate de score se rompe por mayor WPM', () {
      final ranked = MatchResultView.rankPlayers(
        matchWith({
          'lento': const PlayerState(score: 5, wpm: 30),
          'rapido': const PlayerState(score: 5, wpm: 80),
        }),
        isDuel: false,
      );

      expect(ranked.first.key, 'rapido');
    });

    test('duelo: empate de score se rompe primero por MENOS skips', () {
      final ranked = MatchResultView.rankPlayers(
        matchWith({
          // Más WPM pero saltó más preguntas: debe quedar segundo.
          'saltarin': const PlayerState(score: 5, skips: 4, wpm: 90),
          'preciso': const PlayerState(score: 5, skips: 1, wpm: 40),
        }),
        isDuel: true,
      );

      expect(ranked.first.key, 'preciso');
    });

    test('duelo: con mismos skips desempata por WPM', () {
      final ranked = MatchResultView.rankPlayers(
        matchWith({
          'a': const PlayerState(score: 5, skips: 2, wpm: 40),
          'b': const PlayerState(score: 5, skips: 2, wpm: 70),
        }),
        isDuel: true,
      );

      expect(ranked.first.key, 'b');
    });

    test('sin jugadores devuelve lista vacía', () {
      expect(
        MatchResultView.rankPlayers(matchWith(const {}), isDuel: false),
        isEmpty,
      );
    });
  });

  group('MatchResultView.outcomeFor', () {
    test('el winnerId del servidor manda sobre el podio', () {
      final match = matchWith(
        {
          'a': const PlayerState(score: 100),
          'b': const PlayerState(score: 1),
        },
        // El servidor dice que ganó 'b' aunque 'a' tenga más score.
        winnerId: 'b',
        status: 'finished',
      );

      expect(
        MatchResultView.outcomeFor(match, 'b', isDuel: false),
        MatchOutcome.win,
      );
      expect(
        MatchResultView.outcomeFor(match, 'a', isDuel: false),
        MatchOutcome.loss,
      );
    });

    test('sin winnerId cae al primero del podio', () {
      final match = matchWith({
        'a': const PlayerState(score: 1),
        'b': const PlayerState(score: 100),
      });

      expect(
        MatchResultView.outcomeFor(match, 'b', isDuel: false),
        MatchOutcome.win,
      );
      expect(
        MatchResultView.outcomeFor(match, 'a', isDuel: false),
        MatchOutcome.loss,
      );
    });

    test('empate resuelto por el servidor (status finished, winnerId null)',
        () {
      final match = matchWith(
        {
          'a': const PlayerState(score: 50),
          'b': const PlayerState(score: 50),
        },
        status: 'finished',
      );

      expect(
        MatchResultView.outcomeFor(match, 'a', isDuel: false),
        MatchOutcome.draw,
      );
      expect(
        MatchResultView.outcomeFor(match, 'b', isDuel: false),
        MatchOutcome.draw,
      );
    });

    test('empate por podio local (sin resolver aún, mismo score y wpm)', () {
      final match = matchWith({
        'a': const PlayerState(score: 50, wpm: 40),
        'b': const PlayerState(score: 50, wpm: 40),
      });

      expect(
        MatchResultView.outcomeFor(match, 'a', isDuel: false),
        MatchOutcome.draw,
      );
      expect(
        MatchResultView.winnerIdsFor(match, isDuel: false),
        {'a', 'b'},
      );
    });

    test('sin jugadores nadie gana', () {
      expect(
        MatchResultView.outcomeFor(matchWith(const {}), 'a', isDuel: false),
        MatchOutcome.loss,
      );
    });
  });

  group('GlobalStats.fromRecords', () {
    MatchRecord record({
      required bool won,
      required double wpm,
      required double accuracy,
    }) =>
        MatchRecord(
          matchId: 'm',
          mode: GameMode.sprint,
          outcome: won ? MatchOutcome.win : MatchOutcome.loss,
          score: 10,
          wpm: wpm,
          accuracy: accuracy,
          playedAt: 0,
        );

    test('historial vacío devuelve todo en cero sin dividir por cero', () {
      final stats = GlobalStats.fromRecords(const []);

      expect(stats.totalGames, 0);
      expect(stats.winRate, 0);
      expect(stats.avgWpm, 0);
      expect(stats.bestWpm, 0);
      expect(stats.avgAccuracy, 0);
    });

    test('agrega totales, porcentaje de victorias y promedios', () {
      final stats = GlobalStats.fromRecords([
        record(won: true, wpm: 40, accuracy: 0.9),
        record(won: false, wpm: 60, accuracy: 0.7),
        record(won: true, wpm: 50, accuracy: 0.8),
        record(won: false, wpm: 30, accuracy: 1.0),
      ]);

      expect(stats.totalGames, 4);
      expect(stats.winRate, 50);
      expect(stats.avgWpm, 45);
      expect(stats.bestWpm, 60);
      expect(stats.avgAccuracy, closeTo(85, 0.001));
    });

    test('el mejor WPM es el máximo, no el último', () {
      final stats = GlobalStats.fromRecords([
        record(won: true, wpm: 95, accuracy: 1),
        record(won: true, wpm: 20, accuracy: 1),
      ]);

      expect(stats.bestWpm, 95);
    });

    test('un empate no cuenta como victoria ni resta del total', () {
      final stats = GlobalStats.fromRecords([
        MatchRecord(
          matchId: 'm',
          mode: GameMode.sprint,
          outcome: MatchOutcome.win,
          score: 10,
          wpm: 40,
          accuracy: 1,
          playedAt: 0,
        ),
        MatchRecord(
          matchId: 'm',
          mode: GameMode.sprint,
          outcome: MatchOutcome.draw,
          score: 10,
          wpm: 40,
          accuracy: 1,
          playedAt: 0,
        ),
      ]);

      expect(stats.totalGames, 2);
      expect(stats.winRate, 50);
    });
  });
}
