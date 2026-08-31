import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/entities/global_stats.dart';
import '../domain/entities/match_record.dart';

/// Provee el historial de partidas desde Hive.
final historyControllerProvider = FutureProvider<List<MatchRecord>>(
  (ref) => ref.watch(historyRepositoryProvider).getRecent(),
);

/// Estadísticas agregadas del historial. Se recalculan solo cuando el
/// historial cambia, no en cada rebuild de la pantalla.
final globalStatsProvider = Provider<AsyncValue<GlobalStats>>(
  (ref) => ref.watch(historyControllerProvider).whenData(GlobalStats.fromRecords),
);
