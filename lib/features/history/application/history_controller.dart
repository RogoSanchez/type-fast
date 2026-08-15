import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/entities/match_record.dart';

/// Provee el historial de partidas desde Hive.
final historyControllerProvider = FutureProvider<List<MatchRecord>>(
  (ref) => ref.watch(historyRepositoryProvider).getRecent(),
);
