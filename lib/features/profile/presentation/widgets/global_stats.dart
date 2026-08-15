/// Estadísticas globales agregadas client-side a partir del historial local.
class GlobalStats {
  const GlobalStats({
    required this.totalGames,
    required this.winRate,
    required this.avgWpm,
    required this.bestWpm,
    required this.avgAccuracy,
  });

  final int totalGames;
  final double winRate;
  final double avgWpm;
  final double bestWpm;
  final double avgAccuracy;
}