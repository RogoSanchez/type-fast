import '../../../matchmaking/domain/entities/match_outcome.dart';
import 'match_record.dart';

/// Estadísticas globales agregadas client-side a partir del historial local.
class GlobalStats {
  const GlobalStats({
    required this.totalGames,
    required this.winRate,
    required this.avgWpm,
    required this.bestWpm,
    required this.avgAccuracy,
  });

  /// Estadísticas de un historial vacío (todo en cero).
  static const empty = GlobalStats(
    totalGames: 0,
    winRate: 0,
    avgWpm: 0,
    bestWpm: 0,
    avgAccuracy: 0,
  );

  final int totalGames;

  /// Porcentaje de victorias (0-100).
  final double winRate;

  final double avgWpm;
  final double bestWpm;

  /// Precisión media en porcentaje (0-100).
  final double avgAccuracy;

  /// Agrega el historial. Función pura: antes se recalculaba dentro del
  /// `build()` de la pantalla en cada rebuild.
  factory GlobalStats.fromRecords(List<MatchRecord> records) {
    final total = records.length;
    if (total == 0) return empty;

    final wins =
        records.where((r) => r.outcome == MatchOutcome.win).length;
    final totalWpm = records.fold<double>(0, (sum, r) => sum + r.wpm);
    final totalAccuracy = records.fold<double>(0, (sum, r) => sum + r.accuracy);

    var bestWpm = 0.0;
    for (final r in records) {
      if (r.wpm > bestWpm) bestWpm = r.wpm;
    }

    return GlobalStats(
      totalGames: total,
      winRate: (wins / total) * 100,
      avgWpm: totalWpm / total,
      bestWpm: bestWpm,
      avgAccuracy: (totalAccuracy / total) * 100,
    );
  }
}
