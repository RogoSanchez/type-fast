import '../entities/match_record.dart';

abstract interface class HistoryRepository {
  /// Lista de partidas guardadas (más recientes primero).
  Future<List<MatchRecord>> getRecent({int limit = 50});

  Future<void> add(MatchRecord record);
}